# AK27 Release QA Test Matrix

Last updated: 14 December 2026

## Purpose
This matrix separates code/schema review from end-to-end product testing. A feature is not marked PASS until the stated test is completed in the live app using the intended account role and the result is recorded.

## Latest authentication deployment
- [x] Authentication startup recovery update committed as `4dcb2a6593181a60b2fbe5c892ce710bd913c4f3`; GitHub Pages workflow `49149489979` completed successfully on 13 December 2026.
- [x] User-confirmed Android Chrome sign-in and dashboard visibility for Farmer, Buyer, Professional and Admin on 14 December 2026. This confirms dashboard access, not every dashboard feature.

## Test environment and safety
- App: https://bistohasto-ak27.github.io/Agri_Konnekt_27/
- Use existing registered Farmer, Buyer, Professional and Admin accounts. Do not create duplicate accounts for this test.
- Use clearly labelled test listings and test requests. Do not submit real mobile-money payments.
- Do not approve real professional credentials or activate a provider merely to make Browse Services show results.
- Record device, browser, account role, date, expected result, actual result and evidence for every test.
- Never paste passwords, access tokens, service-role keys or private credential documents into test notes.

## Status key
- NOT RUN: no end-to-end evidence yet.
- PASS: expected result observed and recorded.
- FAIL: unexpected result observed; create a defect with reproduction steps.
- BLOCKED: requires a different account, test data, device action or external onboarding.

## Role-based test matrix

| ID | Role | Test | Expected result | Status |
|---|---|---|---|---|
| AUTH-01 | Farmer | Sign in and open dashboard | Farmer dashboard only; no admin controls | PASS |
| AUTH-02 | Buyer | Sign in and open dashboard | Buyer dashboard only; no admin controls | PASS |
| AUTH-03 | Professional | Sign in and open dashboard | Professional dashboard only; provider tools limited to own profile/services | PASS |
| AUTH-04 | Admin | Sign in and open dashboard | Admin moderation tools available only to admin | PASS |
| NOT-01 | Each role | Open notifications | Only notifications addressed to the signed-in user appear | NOT RUN |
| NOT-02 | Each role | Mark one notification read | Only selected notification changes to read | NOT RUN |
| NOT-03 | Each role | Mark all notifications read | All and only the signed-in user's notifications become read | NOT RUN |
| NOT-04 | Two different roles | Compare notification lists | No cross-account notification disclosure | NOT RUN |
| SVC-01 | Professional | Create/edit own service while pending verification | Own service can be managed; it remains unpublished | NOT RUN |
| SVC-02 | Farmer/Buyer | Browse services while provider is pending | Pending/unverified provider is not publicly bookable | NOT RUN |
| SVC-03 | Admin | Review provider credential | Verification is possible only after an accepted credential; rejection requires a reason | NOT RUN |
| SVC-04 | Farmer/Buyer | Browse after legitimate admin verification and service activation | Only verified provider's active service appears | BLOCKED |
| REQ-01 | Farmer/Buyer | Submit service request to a published service | Request is created for the correct provider and requester | BLOCKED |
| REQ-02 | Professional | Respond to own service request | Only allowed status transitions succeed | BLOCKED |
| MKT-01 | Farmer/Seller | Publish a test listing | Listing is owned by seller and displays accurate stock/unit/price | NOT RUN |
| MKT-02 | Buyer | Submit purchase request | Request uses the selected listing, price and available quantity | NOT RUN |
| MKT-03 | Different buyer | Try to read another buyer's request | Access is denied / no row is returned | NOT RUN |
| MKT-04 | Seller | Accept a pending request | Tracked stock decreases exactly once by accepted quantity | NOT RUN |
| MKT-05 | Seller | Complete an accepted request | Completion does not decrement stock again | NOT RUN |
| MKT-06 | Buyer | Cancel own pending request | Status becomes cancelled; buyer cannot cancel after acceptance | NOT RUN |
| MKT-07 | Seller | Attempt to change immutable request fields | Update is rejected | NOT RUN |
| MKT-08 | Buyer/Seller | Attempt to access another party's dispute details | Only reporter and authorised admin can view restricted details | NOT RUN |
| PREM-01 | Farmer/Professional | View plan and subscription status | Correct plan and status shown; no real charge occurs | NOT RUN |
| PREM-02 | User | Submit a clearly fake test payment reference only if test workflow is available | Payment remains pending until authorised admin review; no automatic activation | BLOCKED |
| PREM-03 | Non-admin | Attempt admin payment-review action | Rejected by server-side authorisation | NOT RUN |
| PREM-04 | Admin | Review a test payment record | Only permitted status transitions; audit event recorded | BLOCKED |
| REC-01 | Premium Farmer | Create, search and filter farm records | Own records persist and remain private | NOT RUN |
| REC-02 | Different user | Attempt to read another farmer's records | Access denied / no row returned | NOT RUN |
| MSG-01 | Buyer/Seller | Send a message within a listing conversation | Only the two participants can read the conversation | NOT RUN |
| MSG-02 | Unrelated user | Attempt to read another conversation | Access denied / no row returned | NOT RUN |
| SVC-05 | Farmer/Buyer | Open Browse Services category filter with no active services | Known categories remain selectable; empty results are explained accurately | NOT RUN |
| SI-01 | Buyer | Open SI Knowledge Centre; search `rain`, a multi-word query and a no-match query | Published cards load; search/filter works; drafts remain hidden | NOT RUN |
| SI-02 | Farmer | Open SI Knowledge Centre; search and filter published cards | Farmer can access the section; only published cards appear; no private farm records are exposed | NOT RUN |
| SI-03 | Professional | Open SI Knowledge Centre; search and filter published cards | Professional can access the section; only published cards appear; no provider-private data is exposed | NOT RUN |
| SI-04 | Admin | Confirm editorial review remains separate from member Knowledge Centre | Admin moderation tools remain available; unpublished drafts are not shown to member roles | NOT RUN |
| SI-05 | Signed-in member | Submit private feedback on one published SI card | Feedback is stored privately; duplicate submission is blocked; no public discussion or automatic content change occurs | NOT RUN |
| OFF-01 | Any role | Load app after first successful online visit, then briefly disconnect | Public app shell remains usable; private data is not exposed from cache | NOT RUN |
| MOB-01 | Android | Install/open app and navigate core screens | No blocking layout, navigation or console/runtime errors | NOT RUN |

## Security checks already reviewed (not end-to-end PASS)
- Notification row-level security restricts reads and updates to the recipient; authenticated update privilege is limited to read-state columns.
- Purchase-request RLS and a database trigger constrain buyer/seller status transitions and protect immutable request fields.
- Five SECURITY DEFINER RPCs were reviewed for empty search_path, authenticated-only execution, and auth.uid()-based user/admin checks. Negative role-based invocation tests remain NOT RUN.
- The latest Supabase advisor scan still reports SECURITY DEFINER notices and disabled leaked-password protection. These must be tracked; do not weaken access policies to silence warnings.

## Release gates
1. All AUTH, NOT, SVC, REQ, MKT, PREM, REC and MSG critical tests must be PASS or have an explicitly accepted, documented limitation.
2. No unresolved critical/high severity access-control, payment, stock or data-loss defect.
3. Confirm the latest GitHub Pages workflow deployment succeeded after the latest application-code commit. The Browse Services category fallback (`2bc686a`) and SI search normalization (`7254b3b`) deployments completed successfully. Farmer, Buyer and Professional SI Knowledge Centre navigation is included in commit `75a2658` and its GitHub Pages workflow completed successfully on 13 December 2026; all role-based phone tests remain NOT RUN.
4. Confirm legal terms, privacy, refunds, support and payment disclosures have been reviewed for Zimbabwe operations.
5. Payment production launch remains BLOCKED until merchant onboarding, secure server-side payment verification/webhooks, idempotency and end-to-end reconciliation are complete.
6. SI Knowledge Centre content remains unpublished until subject-matter review and publication metadata are complete.

## Current QA conclusion
Database and code reviews are useful evidence but are not substitutes for signed-off user-journey tests. The matrix starts with NOT RUN unless there is recorded end-to-end evidence. No production payment, provider verification or account impersonation test is authorised by this document.
