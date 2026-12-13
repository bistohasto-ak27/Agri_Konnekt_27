# AK27 Release Readiness and Role-Based QA Checklist

Last updated: 13 December 2026

## Release policy

AK27 is not production-ready solely because GitHub Pages deploys successfully. A release requires the relevant application, database, payment, professional-verification, privacy, and mobile checks below. Never use fabricated credentials, payment confirmations, marketplace transactions, or moderation records to make a test appear successful.

## Deployment baseline

- [x] GitHub Pages workflow for commit `95159460ec6822b2f48c8a3c4322f6b3e6f9e8af` completed successfully.
- [x] Registration form requires acknowledgement of Terms and Conditions and Privacy Policy.
- [x] Registration stores terms/privacy version identifiers and an acceptance timestamp in Supabase auth user metadata.
- [ ] Confirm consent checkbox blocks registration when unchecked on a fresh test registration (do not create duplicate accounts just for this check).
- [ ] Confirm policy links open correctly on Android Chrome.
- [ ] Confirm installed PWA refreshes to current version.
- [x] Public Support Help Centre and feature FAQs added; GitHub Pages deployment confirmed for commit `b55c433f99905d70df7c0189e4a4b83e5979bbc4` (workflow `48965658734`).
- [x] Browse Services category fallback deployed for commit `2bc686a53e00b68489eb109cb63ed3899acf781b`; phone-level regression test remains pending.
- [x] SI Knowledge Centre search normalization deployed for commit `7254b3b13d109c6fa899a01187c8e65742061f77`; phone-level regression test remains pending.
- [x] Farmer, Buyer and Professional dashboards now include the curated SI Knowledge Centre (commit `75a26588f19f9fba5bf0ad681ad529152ad50fb4`); GitHub Pages workflow `49140831089` completed successfully. Role-by-role Android checks remain pending.

## Latest authentication recovery deployment — 13 December 2026

- [x] Updated frontend Supabase SDK loading to try a secondary CDN if the primary CDN fails, then load the existing Supabase configuration in sequence.
- [x] Separated initial session lookup errors from client initialization so a temporary session/network failure does not discard an already-created authentication client.
- [x] GitHub Pages workflow `49149489979` for commit `4dcb2a6593181a60b2fbe5c892ce710bd913c4f3` completed successfully.
- [ ] Confirm login on Android Chrome with an existing account. Until the user confirms, authentication remains unverified end-to-end.

## Role-based functional test matrix

Run using existing test accounts. Do not change account roles to bypass authorization.

### Anonymous visitor
- [ ] Can view public home page and active public listings.
- [ ] Cannot view private dashboards, messages, notifications, farm records, payment records, credentials, or SI feedback.
- [ ] Cannot submit a service request, purchase request, listing report, dispute, or SI feedback without authentication.
- [ ] Registration and login validation work; consent is mandatory for new registrations.

### Farmer
- [ ] Can create and manage own produce/livestock listings.
- [ ] Can edit own listing and change availability only through permitted states.
- [ ] Can browse active listings and verified professional services only.
- [ ] Can submit a service request to an eligible verified provider.
- [ ] Can view and cancel own pending service requests where permitted.
- [ ] Can view own purchase requests and use private messaging with the transaction participant.
- [ ] Can access only own farm records and own notifications.
- [ ] Can open the SI Knowledge Centre and view only published, source-attributed cards.
- [ ] Can submit one report per eligible listing and view only own report.
- [ ] Can open a transaction dispute only as a participant in an eligible accepted/completed purchase.
- [ ] Cannot access Admin, another farmer's records, another user's messages, or professional credential files.

### Buyer
- [ ] Can create purchase requests for active listings.
- [ ] Cannot purchase own listing.
- [ ] Can view own purchase requests and participant-only messages.
- [ ] Can open the SI Knowledge Centre and view only published, source-attributed cards.
- [ ] Can cancel only while the request is pending and permitted by current workflow.
- [ ] Can open eligible transaction disputes and view only own dispute.
- [ ] Cannot view seller-private records, admin queues, or another buyer's requests.

### Professional
- [ ] Can edit own professional profile and submit credential documents within file type/size limits.
- [ ] Cannot mark own credentials accepted or self-verify.
- [ ] Cannot publish service offerings before verification and activation.
- [ ] Can manage own service requests only within allowed state transitions.
- [ ] Can access only own profile, documents, business insights and notifications.
- [ ] Can open the SI Knowledge Centre and view only published, source-attributed cards.
- [ ] Cannot read another provider's credentials or private enquiries.

### Admin
- [ ] Can review professional credentials and provider status; verification requires accepted evidence.
- [ ] Can moderate service offerings and marketplace listings.
- [ ] Can review listing reports and transaction disputes.
- [ ] Can review private SI feedback and change moderation status/internal notes.
- [ ] Can review payment submissions without treating a user-entered reference as proof of payment.
- [ ] Admin-only queues remain inaccessible to non-admin roles.

## Database and security release gates

- [x] RLS enabled on public application tables.
- [x] Anonymous SELECT is limited to intended public plan/listing data.
- [x] Missing foreign-key indexes and auth.uid() RLS initplan warnings addressed.
- [x] SECURITY DEFINER RPC functions reviewed for locked search_path and expected authenticated grants.
- [ ] Execute role-by-role tests against all overlapping permissive policies before any policy consolidation.
- [ ] Confirm user A cannot read or update user B's records for each private table.
- [ ] Confirm invalid state transitions fail at the database layer, not only in the UI.
- [ ] Confirm accepted purchase request decrements tracked stock once, and failed acceptance does not change stock.
- [ ] Confirm payment and subscription state changes require trusted admin/provider workflow.

## SI Knowledge Centre release gates

- [x] Six initial SI knowledge cards are stored as drafts.
- [x] Admin editorial workflow and private feedback queue are deployed.
- [x] Public card query includes the card ID needed for feedback linkage.
- [ ] Qualified subject-matter reviewer checks each source, wording, geographic scope, and review date before publication.
- [ ] Do not publish veterinary, crop, environmental-health or seasonal guidance before the appropriate review.
- [ ] Keep SI-B generative assistant disabled until provider, budget, security architecture, evaluation and consent are approved.
- [ ] Do not describe the current searchable Knowledge Centre as a conversational AI assistant.

## Commercial and legal release gates

- [ ] Zimbabwe-qualified legal review of Terms, Privacy and Refunds pages.
- [ ] Confirm merchant onboarding, payment provider terms, settlement, fees, refunds and support process.
- [ ] Test real payment end-to-end in provider-approved test mode before accepting live payments.
- [ ] Confirm subscription activation, renewal, expiry, cancellation and failed-payment handling.
- [ ] Keep paid features in test/pending state until payment is independently verified.
- [ ] Do not claim professional verification without accepted credentials and admin review.

## Engineering review notes — 12 December 2026

- [x] Service worker cache scope reviewed and narrowed in commit `86875ddb55fd64a26b4b6f0fa02b027bfb56ef12` (cache v58): app shell, same-origin static assets and manifest only; Supabase/API/third-party requests and other dynamic same-origin requests are not intercepted by the asset-cache handler.
- [x] Offline navigation fallback remains available through the cached app shell. This is a code-review result, not proof of successful offline use on a physical device.
- [x] Navigation cache isolation corrected in commit `40547aadf8371ab7daffb53c82fa454bd3c39adc` (cache v59): only the app root or `index.html` navigation can update the offline homepage cache; standalone pages such as Support cannot overwrite it. JavaScript syntax check passed. GitHub Pages deployment confirmed by successful build/deploy workflow `48988494988` for follow-up commit `2cf8afb271abe600c90b9e9f166eabcaec5bf8b8`; Android verification remains pending.
- [x] Notification UI routing reviewed for Farmer, Buyer, Professional and Admin dashboards. Entity-specific destinations exist for service requests, purchase requests, payments/subscriptions, marketplace reports and transaction disputes; all other admin notifications fall back to professional credential review. End-to-end role testing remains outstanding.
- [ ] Verify on Android that the installed app refreshes after the v61 deployment and that offline fallback works without exposing private or stale dynamic data.
- [ ] Test every notification destination with genuine test events for each role; confirm the destination record is visible to the recipient and inaccessible to other roles.

## Mobile and PWA checks

- [ ] Test on Android Chrome at narrow screen width: home, registration, login, all dashboards, forms, modals, tables and navigation.
- [ ] Check low-bandwidth behavior and readable connection/error messages.
- [ ] Check keyboard focus, labels, validation feedback and touch target spacing.
- [x] Updated the PWA manifest to use the full-resolution 1254x1254 AK27 master logo as the sole launcher icon, removing the old small 192x192 icon that caused the installed app mark to look undersized. The master PNG was visually checked against the user's second attachment; source artwork is preserved. A dedicated 512x512 derivative is still a follow-up compatibility improvement.
- [ ] Verify service worker update and offline fallback without serving stale private data.
- [ ] Confirm no secrets or service-role keys are shipped in frontend files.

## Launch decision

A successful static-site deployment is necessary but not sufficient. Mark a release gate complete only after the relevant test has been performed and its result recorded. Outstanding professional verification, real payment onboarding, legal review and expert SI content review are launch blockers for the corresponding commercial or advice features.


### Android launcher icon sizing correction
- [x] Added `maskable` purpose alongside `any` for the full-resolution 1254x1254 AK27 master logo so Android can use the adaptive launcher-icon path rather than shrinking the non-maskable artwork into a white inset tile.
- [x] Bumped the service-worker cache to v61 so the updated manifest is fetched.
- [x] GitHub Pages deployment for commit `5bc3c020bca3a29a50277df450e4f4b78ee65a16` completed successfully (workflow `48992944689`); this confirms publication, not physical-device icon rendering.
- [ ] Reinstall on a physical Android device and confirm the full logo and wording remain visible under the device icon mask; if any edge text is clipped, revise the maskable safe-area artwork.

### Marketplace moderation notification constraint fix — 12 December 2026
- [x] Corrected the notification table CHECK constraints to allow the existing marketplace listing-report and purchase-dispute event/entity types. Before this migration, the report/dispute notification triggers attempted values rejected by the table constraints, which could roll back the originating submission.
- [x] Applied Supabase migration `allow_marketplace_moderation_notifications`; re-read both constraints and confirmed the two event types and entity types are now accepted.
- [x] Confirmed the listing-report and purchase-dispute notification triggers remain installed.
- [ ] Submit one controlled listing report and one eligible transaction dispute using separate existing test accounts; confirm each insert succeeds and an Admin notification routes to the correct queue. Do not fabricate a payment or professional-verification event.


### Android launcher safe-area follow-up — 12 December 2026
- [x] Added a dedicated 512x512 maskable SVG launcher asset at `assets/ak27-launcher-maskable.svg`. It embeds the existing full-resolution AK27 master PNG without editing its pixels or colours, places it on the existing cream brand background, and scales the complete circular artwork to 78% of the square canvas to preserve edge lettering within the Android maskable safe area.
- [x] Manifest now declares the original 1254x1254 master PNG for `any` and the 512x512 SVG for `maskable`; service-worker cache version is v62 and includes the new asset.
- [x] GitHub Pages deployment for commit `172b4fc95e6b848b59696fb7069d59fbcd4c496a` succeeded (workflow `48994240035`).
- [ ] Physical Android reinstall and visual confirmation remain pending. The deployed configuration does not prove the icon renders correctly on every Android launcher.
- [ ] Confirm that the maskable SVG is accepted by the target Samsung launcher. If not, prepare a PNG derivative from the same unchanged master artwork while retaining the same safe-area layout.


### Supabase advisory review — 12 December 2026
- [x] Rechecked current Supabase warning-level issues. Five SECURITY DEFINER RPCs are intentionally executable by authenticated users and each function body contains an authorization/ownership check; all five set an empty search_path and schema-qualify referenced objects. The three admin RPCs explicitly check membership in `admin_users`; the subscription request and payment-submission RPCs bind operations to `auth.uid()`. These warnings are documented, not blindly silenced by revoking required application access.
- [ ] Retain targeted negative tests proving non-admin callers cannot invoke admin actions, users cannot submit payment references for another member's subscription, and payment references cannot activate subscriptions without trusted admin review.
- [ ] Ten multiple-permissive-policy performance warnings remain across listings, purchase requests, service offerings/providers, subscription events and professional-document/review tables. Do not consolidate until role-by-role behaviour and cross-user isolation tests are complete.
- [ ] Leaked-password protection remains disabled on the current Supabase plan; enable it if/when the project plan supports the control.
- [x] No database policy or function privileges were changed during this advisory review.


### Notification read-state permission fix — 12 December 2026
- [x] Audited `ak27_notifications` RLS: authenticated users can SELECT only rows where `recipient_id = auth.uid()`; UPDATE policy has both USING and WITH CHECK bound to the same recipient.
- [x] Found a privilege gap: the RLS UPDATE policy existed, but the authenticated role lacked SQL UPDATE privilege, so in-app mark-read actions could fail even for a notification's recipient.
- [x] Granted column-level UPDATE only on `is_read` and `read_at` to `authenticated`; no permission to change notification recipient, title, body, entity or event fields was granted.
- [x] Verified after the grant: authenticated can update `is_read` and `read_at`; cannot update `title`; anon has no SELECT or INSERT access. RLS recipient isolation remains in force.
- [ ] Test mark-one-read and mark-all-read using the existing Farmer, Buyer, Professional and Admin accounts; verify a second account cannot read or update another user's notification.
- [ ] Verify notification destination routing with genuine request, credential, report, dispute and subscription events. Static code review alone is not end-to-end verification.


### Purchase-request write-path hardening — 12 December 2026
- [x] Reviewed purchase-request RLS, constraints and triggers. Existing row policies restricted allowed status transitions, but the authenticated role had no UPDATE privilege at all; direct status changes could therefore fail despite the policies.
- [x] Granted authenticated users column-level UPDATE on `status` only. Verified table-level UPDATE remains false; UPDATE on `quantity_requested` and `buyer_id` remains false; anon UPDATE remains false.
- [x] Added `protect_purchase_request_updates` BEFORE UPDATE trigger. It rejects changes to request identity, parties, listing, quantity, unit, unit price, buyer note and creation time. It enforces buyer pending→cancelled and seller pending→accepted/rejected or accepted→completed transitions for end-user sessions.
- [x] Verified the trigger is enabled and the function uses an empty search_path. Existing RLS SELECT and UPDATE policies remain in place.
- [ ] Run authenticated end-to-end tests using existing Buyer and Farmer/Seller accounts: buyer cancellation; seller accept/reject; seller completion; ensure stock is decremented exactly once on acceptance; verify attempts to alter immutable request fields fail.
- [x] Added the reproducible SQL migration at `supabase/migrations/20261212160849_protect_purchase_request_updates.sql`; applied the migration to the live Supabase project and confirmed version `20261212160849` is recorded in migration history.


### Post-migration advisor recheck — 12 December 2026
- [x] Re-ran Supabase security/performance advisory checks after the purchase-request migration. The existing five SECURITY DEFINER warnings and leaked-password warning remain; no new SECURITY DEFINER function was introduced by this migration.
- [x] The purchase-request multiple-permissive-UPDATE warning now lists the three intentionally separate buyer-cancel, seller-respond and seller-complete policies. They express distinct allowed transitions; do not merge without equivalent transition tests.
- [ ] Formal negative/positive RLS tests and authenticated app-level status-change tests remain required. Supabase documentation recommends database tests that assert allowed and denied operations for anon and authenticated roles.
