const CACHE_NAME = 'ak27-v68-cache';
const APP_SHELL = ['./', './index.html', './manifest.webmanifest', './assets/ak27-logo.png', './assets/ak27-logo-master.png', './assets/ak27-launcher-maskable.svg'];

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

self.addEventListener('push', event => {
  let payload = {};
  try {
    payload = event.data ? event.data.json() : {};
  } catch (_) {
    payload = { body: event.data ? event.data.text() : '' };
  }

  const title = typeof payload.title === 'string' && payload.title.trim()
    ? payload.title.trim().slice(0, 100)
    : 'AK27 update';
  const options = {
    body: typeof payload.body === 'string' && payload.body.trim()
      ? payload.body.trim().slice(0, 180)
      : 'You have a new update in Agri_Konnekt 27.',
    icon: './assets/ak27-logo-master.png',
    badge: './assets/ak27-logo.png',
    tag: typeof payload.tag === 'string' ? payload.tag.slice(0, 100) : 'ak27-update',
    renotify: false,
    data: {
      url: './',
      entity_type: typeof payload.entity_type === 'string' ? payload.entity_type : ''
    }
  };

  event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener('notificationclick', event => {
  event.notification.close();
  event.waitUntil((async () => {
    const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const client of windows) {
      if ('focus' in client) {
        await client.focus();
        client.postMessage({
          type: 'AK27_OPEN_NOTIFICATION',
          entity_type: event.notification.data?.entity_type || ''
        });
        return;
      }
    }
    await self.clients.openWindow(new URL('./', self.registration.scope).href);
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  if (request.mode === 'navigate') {
    const appRootPath = new URL('./', self.registration.scope).pathname;
    const appIndexPath = new URL('./index.html', self.registration.scope).pathname;
    const isAppShellNavigation =
      url.pathname === appRootPath || url.pathname === appIndexPath;

    event.respondWith(
      fetch(request)
        .then(response => {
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
