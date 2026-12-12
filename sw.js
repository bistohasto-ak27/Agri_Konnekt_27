const CACHE_NAME = 'ak27-v59-cache';
const APP_SHELL = ['./', './index.html', './manifest.webmanifest', './assets/ak27-logo.png', './assets/ak27-logo-master.png'];

self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(cache => cache.addAll(APP_SHELL))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(
        keys.filter(key => key.startsWith('ak27-') && key !== CACHE_NAME)
          .map(key => caches.delete(key))
      ))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  // Keep Supabase, APIs, third-party resources and non-static same-origin
  // requests outside the app cache. Private/dynamic responses must stay network-only.
  if (url.origin !== self.location.origin) return;

  if (request.mode === 'navigate') {
    const appRootPath = new URL('./', self.registration.scope).pathname;
    const appIndexPath = new URL('./index.html', self.registration.scope).pathname;
    const isAppShellNavigation =
      url.pathname === appRootPath || url.pathname === appIndexPath;

    event.respondWith(
      fetch(request)
        .then(response => {
          // Only the AK27 app shell may update the offline homepage cache.
          // Standalone pages such as Support must never overwrite index.html.
          if (response && response.ok && isAppShellNavigation) {
            const copy = response.clone();
            caches.open(CACHE_NAME).then(cache => cache.put('./index.html', copy));
          }
          return response;
        })
        .catch(() => caches.match('./index.html'))
    );
    return;
  }

  const isStaticAsset =
    url.pathname.includes('/assets/') ||
    url.pathname.endsWith('/manifest.webmanifest');

  if (!isStaticAsset) return;

  event.respondWith(
    caches.match(request).then(cached => {
      if (cached) return cached;
      return fetch(request).then(response => {
        if (response && response.ok) {
          const copy = response.clone();
          caches.open(CACHE_NAME).then(cache => cache.put(request, copy));
        }
        return response;
      });
    })
  );
});
