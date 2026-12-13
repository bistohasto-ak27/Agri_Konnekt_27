# Agri_Konnekt 27 (AK27)

**Descriptor:** Agriculture • Livestock • Veterinary • Environmental Health  
**Tagline:** Connecting Zimbabwe first, growing across Africa  
**Market:** Zimbabwe first; wider African expansion after local validation  
**Release direction:** Controlled early access targeted for 22 December 2026, subject to launch gates; broader launch and expansion in 2027  
**Current stage:** MVP feature build, security hardening and launch-readiness testing

AK27 is a mobile-first agricultural marketplace and professional-services platform designed to connect farmers, buyers, sellers and appropriately verified agricultural, livestock, veterinary and environmental-health professionals. The platform prioritises lightweight use on mobile devices and lower-bandwidth connections.

## Repository and deployment

- GitHub repository: https://github.com/bistohasto-ak27/Agri_Konnekt_27
- Live GitHub Pages: https://bistohasto-ak27.github.io/Agri_Konnekt_27/
- Frontend entry: `index.html`
- Backend: Supabase Auth, PostgreSQL, Row Level Security, RPC functions, database triggers and Realtime.
- Supabase project reference: `jsarojhthjrzyltfwepr`
- Progressive Web App: installable web app with an application manifest, service worker and cached app shell.

## Product modules

- Public website, marketplace discovery and professional-services discovery.
- Public AK27 Support Help Centre with expandable FAQs and troubleshooting guidance for account access, verification, purchases, notifications, Premium status and SI limitations.
- Farmer dashboard: produce and livestock listings, service requests, purchase requests, private messages, notifications, profile and Premium Farmer tools.
- Buyer dashboard: marketplace browsing, purchase requests, purchase tracking, private messages and notifications.
- Professional dashboard: profile, service listings, service requests, business insights, messages, notifications and Professional Plus tools.
- Admin dashboard: professional credential review, service moderation, subscription/payment review, marketplace reports and transaction disputes.
- Marketplace safety: listing reports, transaction disputes, admin moderation and stock reservation when a seller accepts a purchase request.
- In-app notifications for key marketplace, service, payment and moderation events.
- Premium Farmer farm and livestock records with search, category filters, editing and deletion.
- Membership plans: Premium Farmer (USD 3/month) and Professional Plus (USD 5/month).

## Backend, privacy and security

Supabase provides authentication, data storage and role-aware access. Sensitive records are protected with Row Level Security. User-submitted reports and transaction disputes have participant/admin access controls. Stock reservation is performed atomically when a pending purchase request is accepted. Web Push notifications are implemented through the service worker and an authenticated Supabase Edge Function. A test notification was reported successfully delivered to one registered Android/Chrome device; broader browser/device coverage still requires testing.

Never put payment secret keys or Supabase service-role credentials in frontend code or commit them to this repository. Payment checkout and webhook processing must run server-side and verify provider signatures and transaction state before activating a paid entitlement.

## Payment status — not live

Subscription plans and a manual payment-reference/admin-review workflow exist. Payonify project **Agri_Konnekt 27** has been created, but merchant onboarding and live activation have not been confirmed. The provider dashboard was last observed in Test Mode. Secure server-side checkout, provider-verified and idempotent webhooks, reconciliation and live transaction tests remain outstanding. Test subscriptions are not proof of payment and must not be represented as real paid memberships.

## SI — Super Intelligent

SI is AK27's Zimbabwe-first agricultural and professional-services intelligence initiative. The live-site preview provides a curated, searchable Knowledge Centre with source links and topic filters. Its six initial static cards remain clearly labelled **Editorial review pending**.

A private Supabase editorial store and Admin dashboard workflow have now been implemented in the repository/database: administrators can draft cards, submit them for review, record reviewer identity and qualification, publish reviewed cards, and archive outdated material. Only published cards are readable publicly; editorial writes are restricted by Row Level Security to registered AK27 administrators. Six initial draft cards have been loaded into the editorial store; none has been published through this workflow. Admin-entered reviewer details are not independently credential-verified.

The source register and implementation gates are maintained in [docs/SI-KNOWLEDGE-BASE-REGISTER.md](./docs/SI-KNOWLEDGE-BASE-REGISTER.md) and [docs/SI-IMPLEMENTATION-PLAN.md](./docs/SI-IMPLEMENTATION-PLAN.md). This is **not a conversational AI assistant**: no chat endpoint, model provider, retrieval index, API key or paid inference has been activated. SI will not diagnose or prescribe, access another member's private data, or perform writes/payments/moderation/verification autonomously. Any future model calls require a secure authenticated server-side gateway and explicit provider/budget approval.

## Current release gates

1. Complete payment-provider merchant onboarding and confirm live eligibility; keep paid checkout disabled until secure integration and verification are ready.
2. Implement and test secure Supabase Edge Functions for checkout and signed, idempotent payment webhooks.
3. Complete genuine professional credential review before publishing professional services. No provider should be marked verified without acceptable evidence.
4. Run end-to-end tests using the existing Farmer, Buyer, Professional and Admin test accounts; verify role boundaries, listing/report/dispute flows, stock handling, notifications and subscription entitlements.
5. Verify the installed PWA appearance on Android, including the updated home-screen icon, and test install/update behaviour.
6. Review public-facing content, sample/demo listings and service availability before inviting external users.
7. Have the Terms, Privacy and Refunds policies reviewed by a Zimbabwe-qualified legal practitioner and align them with actual operations and payment-provider terms.
8. Complete operational support, incident handling, backup/recovery and data-retention checks before wider commercial release.

The 22 December 2026 early-access target is conditional, not a promise of production readiness. If payment, credential, legal or critical security gates remain open, limit the release to a clearly labelled non-payment pilot or defer public access. The wider commercial launch remains a 2027 objective.

## SI — Super Intelligent

SI is planned as AK27's Zimbabwe-focused agricultural and professional-services assistant. The current work is documented in:

- [SI Zimbabwe Knowledge Register](./docs/SI-KNOWLEDGE-BASE-REGISTER.md) — source inventory, draft knowledge cards, safety boundaries and English evaluation prompts.
- [SI Secure Implementation Plan](./docs/SI-IMPLEMENTATION-PLAN.md) — no-cost Knowledge Centre stage, secure assistant architecture, consent rules and release gates.

The source register and architecture are design/curation work, not a live AI assistant. No model provider, paid inference budget, API key, retrieval index or SI chat endpoint is approved or deployed. English is the initial language target; Ndebele and Shona remain gated on competent review.

## Legal and support pages

- [Terms and Conditions](./terms.html)
- [Privacy Policy](./privacy.html)
- [Refunds and Payment Policy](./refunds.html)
- [Support](./support.html)

These documents are working drafts and require legal review before commercial launch. Keep them aligned with the actual live features, data processors and payment flow.

## Development principles

- Preserve existing working functionality; make minimal, controlled changes.
- Prioritise responsive mobile use and low-data performance.
- Test role boundaries, database policies and lifecycle transitions.
- Distinguish implemented, committed, deployed, tested and user-confirmed states.
- Clearly label sample/demo content.
- Do not claim provider verification, payment receipt, push notifications or live deployment without evidence.
- Update the AK27 Master Project Dossier, Application Catalogue and Development Log after meaningful changes.

## Local development and GitHub Pages

The current frontend is a static site hosted through GitHub Pages and uses Supabase for backend services. Keep GitHub Pages configured for the `main` branch and repository root unless deployment architecture is deliberately changed. Review current repository files before replacing or restructuring anything.


### SI Knowledge Centre feedback

Signed-in members can submit private feedback on published SI knowledge cards (inaccurate, outdated, unclear, broken source, or other). Feedback is visible to its reporter and AK27 administrators only. Administrators can triage feedback and record internal action notes; feedback is not a public comment system and does not permit member edits to SI content.
