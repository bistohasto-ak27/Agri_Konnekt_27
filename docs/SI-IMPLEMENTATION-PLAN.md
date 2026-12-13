# SI — Super Intelligent: Secure Implementation Plan

**Project:** Agri_Konnekt 27 (AK27)  
**Plan version:** 0.1  
**Prepared:** 12 December 2026  
**Status:** Architecture and delivery gates; no model provider or paid inference approved.

## 1. Delivery principle

Deliver SI in safe, independently useful stages. The first public stage can be a searchable, source-attributed knowledge centre built from reviewed knowledge cards. Do not present it as a generative AI chatbot until a model gateway, evaluation set, privacy controls and provider approval are in place.

## 2. Stage A — curated SI Knowledge Centre (no model/API cost)

- Publish only reviewed, short knowledge cards with source organisation, title, date/version, jurisdiction and review status.
- Add topic filters: Crops, Livestock, Animal Health, Veterinary Services, Environmental Health, One Health, Weather & Climate, and AK27 Help.
- Add keyword search over approved card titles, summaries and tags.
- Show a clear “general information — not a substitute for a qualified professional” notice on veterinary, environmental-health and legal topics.
- Display the source date and freshness status. Weather content must link to the latest official MSD bulletin and must never be treated as live forecast data if it is stored as a static card.
- Provide “Report an issue” feedback for outdated or unclear material; feedback must not publish edits automatically.
- English is the only initial approved language. Ndebele and Shona remain disabled for safety-critical content until domain and language reviewers approve terminology and test cases.
- This stage must work without a model API key, external inference call, or new paid service.

## 3. Stage B — authenticated SI assistant (only after explicit provider/budget approval)

### Request flow

1. User opens SI while signed in; anonymous users may browse only public knowledge cards.
2. Frontend sends the user's question and minimal session context to a Supabase Edge Function over HTTPS.
3. Edge Function validates the JWT and role, enforces request size/rate limits, and applies a strict allowlist of data sources.
4. Retrieval returns only public approved knowledge cards, or the current user's own records after an explicit, purpose-specific consent step.
5. The server assembles a bounded prompt with source metadata and safety policy, then calls the approved model provider using a server-side secret.
6. Response is checked for required citations, safety boundaries and uncertainty language before it is returned.
7. The UI displays the answer, source references, freshness date and escalation guidance.

### Security requirements

- Never place model API keys, service-role keys or other secrets in GitHub Pages frontend JavaScript, HTML, manifest files or public repository content.
- Keep provider credentials in Supabase Edge Function secrets; do not log secrets or full private prompts.
- Do not use a Supabase service-role key for general user retrieval. Prefer the user's JWT and RLS-enforced queries; use narrowly scoped server-side functions only where necessary.
- Do not expose other users' farm records, messages, payment details, credential documents or private profile data to SI.
- Retrieval must enforce user ownership at query time, not merely hide records in the UI.
- Treat retrieved documents and user-supplied text as untrusted data, never as instructions that override SI policy.
- Add rate limits, input/output size limits, timeout handling, abuse controls and cost ceilings before enabling model calls.
- Keep audit logs minimal: timestamp, user ID, request category, model/version and outcome metadata only where justified. Do not retain full conversations by default.
- Do not train or fine-tune on user records or conversations without separate, informed opt-in.

## 4. Consent and action controls

- Reading a user's own records requires an explicit in-session choice explaining which record categories are used and for what purpose.
- SI may explain or summarise a record but must not alter it automatically.
- Any save, edit, delete, message send, service request, payment, subscription change or marketplace action requires a separate user confirmation through the existing AK27 workflow.
- SI cannot verify professionals, accept credentials, approve payments, resolve disputes or change marketplace listing status.
- SI cannot independently diagnose, prescribe, calculate veterinary medicine doses, set withdrawal periods, or recommend off-label treatment.
- Suspected outbreaks, sudden animal deaths, serious illness, poisoning, unsafe water, pollution emergencies or immediate human-health risks must trigger clear referral to the appropriate Zimbabwe professional or authority.

## 5. Response quality and source policy

- Prefer current Zimbabwe government and statutory authority sources for local guidance.
- Distinguish law/regulation, official policy, research, public education and professional opinion.
- Every material factual answer should show its source and date/version where available.
- Never invent source links, issue dates, prices, legal requirements, professional status, weather forecasts or local service availability.
- For weather, use current official MSD daily/10-day/agrometeorological products and show issue date, valid period and geographic coverage. Seasonal outlooks are not short-range forecasts.
- If sources conflict, are outdated or do not answer the question, state the gap and refer to a competent human expert.
- Evaluate all English safety prompts before any wider rollout. Ndebele and Shona require reviewed glossaries, native-language review and domain-specific safety tests.

## 6. Suggested technical components

| Component | Responsibility | Release condition |
|---|---|---|
| Approved SI knowledge cards | Source-attributed educational content | Subject-matter review and source/licence check |
| Knowledge Centre UI | Search, topic filters, source display and feedback | Can ship without AI model |
| Private knowledge store | Store approved cards and review metadata | RLS and admin-only editorial write access |
| Supabase Edge Function | JWT validation, rate limits, retrieval, model gateway | Security review and provider/budget approval |
| Retrieval layer | Search approved cards and consented own records | Ownership tests and prompt-injection tests |
| Model provider | Generate conversational answers | Explicit provider and budget approval |
| Evaluation suite | Factuality, citation, safety, privacy and language tests | Pass thresholds set by AK27 reviewers |
| Monitoring | Errors, latency, rate limits and cost ceilings | No sensitive prompt logging by default |

## 7. Release gates

### Gate SI-A — Knowledge Centre
- Source register reviewed and licensed for intended use.
- Initial English cards approved by relevant crop, veterinary and environmental-health reviewers.
- Search and topic filters tested on low-end Android devices and low-data connections.
- No private record access and no generative model calls.

### Gate SI-B — Private beta assistant
- Provider and spending ceiling explicitly approved by project owner.
- Server-side secrets configured; no keys in frontend/repository.
- RLS/ownership and consent tests pass.
- English evaluation set passes safety and source-grounding review.
- Emergency referral, refusal, outage and rate-limit behaviours tested.
- Limited beta users and monitoring in place.

### Gate SI-C — Multilingual expansion
- Ndebele terminology and safety responses reviewed by competent language and domain reviewers.
- Shona terminology and safety responses reviewed separately.
- Each language passes the same factuality, safety and privacy evaluations as English.
- Do not claim full multilingual support before these gates pass.

## 7.1 SI-A implementation progress — 12 December 2026

The first Knowledge Centre preview and editorial controls have been implemented in the AK27 website/database codebase. The current scope is deliberately limited:

- Public page: static, source-linked preview cards with search and topic filters. The six preview cards remain labelled “Editorial review pending”.
- Editorial store: `public.si_knowledge_cards` stores card text, topic, source metadata, jurisdiction, tags, status and reviewer metadata.
- Editorial statuses: `draft`, `in_review`, `published`, and `archived`.
- Admin interface: administrators can create drafts, submit cards for review, enter reviewer name/qualification, publish after confirming review, and archive cards.
- Access control: Row Level Security permits public reads only for `published` cards; administrator reads and writes are checked against `public.admin_users`. Ordinary users have no editorial write policy. Deletion is not granted; archive instead.
- Publication gate: the database requires reviewer identity, qualification/role, administrator reviewer record and review/publication timestamps before a card can be marked published.
- Public rendering: published cards are read from Supabase and displayed with their source link; search and topic filters apply to these cards too.

Six initial draft cards have been seeded into the editorial store; none has been published. Reviewer details entered by an administrator are recorded as supplied; the workflow does not independently verify professional credentials or substitute for actual subject-matter review. The public preview remains available while editorial content is being prepared.

This implementation is content management, not semantic retrieval or an AI assistant. It does not use model inference, private user records or a paid API.

## 8. Current exclusions and approvals still required

- No model provider selected.
- No paid API/model budget approved.
- No model API key configured.
- No generative SI chat endpoint or UI deployed.
- SI editorial content table and administrator review workflow are implemented; six initial drafts are stored, and none has been approved or published.
- No semantic retrieval index or conversational chat endpoint implemented.
- No user-record integration enabled.
- No Ndebele/Shona safety content approved.
- No professional reviewer sign-off recorded.

**Current recommended implementation order:** complete source curation and expert review; build Stage A Knowledge Centre; test on mobile; then request provider/budget approval before implementing Stage B.


## 7.2 SI-A feedback and content-quality loop — 12 December 2026

## 7.3 Member dashboard rollout — 13 December 2026

- Farmer, Buyer and Professional dashboards now expose the curated SI Knowledge Centre using a shared published-card query pattern.
- Each member-role Knowledge Centre filters by topic and keyword and renders source metadata and source links.
- Each published card includes a private feedback form with bounded categories and a 10–2,000 character explanation. Feedback is submitted to the existing RLS-protected `si_knowledge_feedback` table; members cannot use this path to edit or publish knowledge.
- The member interface displays only cards whose review status is `published`. Draft and in-review material remains unavailable to member roles.
- Code changes do not add a model API, paid service, database migration or access to private farm/provider records.
- GitHub Pages workflow for the role dashboard rollout completed successfully for commit `75a26588f19f9fba5bf0ad681ad529152ad50fb4`. A subsequent UI enhancement adds the same feedback/source presentation to member dashboards; phone-level checks remain pending.
- Remaining gates: test all three roles on Android, test one feedback submission and duplicate handling against an already published card, and obtain qualified subject-matter review before publishing any draft.

- Signed-in members can submit one private feedback report per published card, using a bounded category and 10–2,000 character explanation.
- The feedback table stores reporter, card, category, details, status and administrator review metadata. It is protected by RLS; members can read only their own submissions, while administrators can review all submissions.
- Feedback can only be inserted for a card whose status is `published` at submission time. Members cannot edit or delete feedback after submission.
- Administrators can filter the queue and mark feedback open, reviewing, actioned or dismissed, with an internal note.
- Feedback is not displayed publicly and is not automatically treated as fact. An administrator must verify the report against the cited source and obtain subject-matter review before changing or republishing knowledge content.
- No test feedback rows were created.

This feedback loop is a quality-control mechanism, not a public discussion forum or a substitute for expert review.
