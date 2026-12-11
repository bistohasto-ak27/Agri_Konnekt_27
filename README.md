# Agri_Konnekt 27 (AK27)

**Descriptor:** Agriculture • Livestock • Veterinary • Environmental Health  
**Tagline:** Connecting Zimbabwe first, growing across Africa  
**Target launch:** 2027  
**Current stage:** Active MVP development and merchant onboarding

AK27 is a Zimbabwe-first, mobile-oriented agricultural marketplace and professional services platform. It is designed to connect farmers, buyers, sellers and verified agricultural, livestock, veterinary and environmental-health professionals. The longer-term direction is expansion across Africa after the Zimbabwe launch is stable.

## Repository and deployment

- GitHub repository: https://github.com/bistohasto-ak27/Agri_Konnekt_27
- GitHub Pages: https://bistohasto-ak27.github.io/Agri_Konnekt_27/
- Frontend entry: `index.html`
- Backend: Supabase Auth, PostgreSQL, Row Level Security, RPC functions and database triggers.
- Supabase project reference: `jsarojhthjrzyltfwepr`

## Product modules

- Public website and marketplace discovery.
- Farmer dashboard: produce and livestock listings, browse services, requests, messages, notifications, profile and Premium Farmer tools.
- Buyer dashboard: marketplace purchase requests, purchases, profile, messages and notifications.
- Professional dashboard: profile, service listings, service requests, business insights, messages, notifications and Professional Plus tools.
- Admin dashboard: professional verification, service moderation, subscription/payment review and platform overview.
- Shared notifications for service and purchase request lifecycle events.
- Premium Farmer farm records with search, category filter, edit and delete.
- Membership plans: Premium Farmer (USD 3/month) and Professional Plus (USD 5/month).

## Backend and security

Supabase provides authentication, database and role-aware access. Sensitive records are protected with Row Level Security. Payment integration must use server-side functions and provider-verified webhooks. Never place payment secret keys in frontend code or commit them to this repository.

## Payment status — important

Subscription plans and a manual payment-reference/admin-review workflow have been implemented. Payonify project **Agri_Konnekt 27** has been created and merchant onboarding is in progress as a Zimbabwe Sole Trader because the platform is currently individually operated. The owner intends to move the business into a registered company later.

**Live payment processing is not yet confirmed.** The Payonify dashboard was last observed in Test Mode; merchant activation, secure Edge Functions, checkout, webhook verification and live transaction testing remain outstanding. A temporary Professional Plus test entitlement is not a real payment.

## Current known release blockers

1. Complete Payonify merchant activation and confirm live eligibility.
2. Implement secure Supabase Edge Functions for checkout creation and verified/idempotent webhook processing.
3. Test payment reconciliation and subscription activation in sandbox, then live after approval.
4. Complete professional credential review before public service activation.
5. Verify GitHub Pages deployment and perform end-to-end role-based tests.
6. Review legal documents with a Zimbabwe-qualified legal practitioner before commercial launch.

## Legal and support pages

- [Terms and Conditions](./terms.html)
- [Privacy Policy](./privacy.html)
- [Refunds and Payment Policy](./refunds.html)
- [Support](./support.html)

These documents are working drafts and should be legally reviewed and kept aligned with the live service and payment-provider agreements.

## Development principles

- Preserve existing working functionality; make minimal, controlled changes.
- Prioritise responsive mobile use and low-data performance.
- Test role boundaries, database policies and lifecycle transitions.
- Distinguish code committed from code deployed and user-tested.
- Clearly label sample/demo content.
- Do not claim provider verification, payment receipt or live deployment without evidence.
- Update the Engram AK27 Master Project Dossier, Application Catalogue and Development Log after every meaningful change.

## Local development and GitHub Pages

The current site is a static frontend hosted through GitHub Pages and uses Supabase for backend services. Keep GitHub Pages configured for the `main` branch and repository root unless deployment architecture is deliberately changed. Review the current repository files before replacing or restructuring anything.
