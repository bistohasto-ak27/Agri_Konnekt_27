# AK27 Database Performance Review

**Review date:** 12 December 2026  
**Project:** Agri_Konnekt 27 Supabase production project

## Changes applied

### Foreign-key indexes
Supabase Performance Advisor identified 22 foreign-key columns without a covering index. Added one B-tree index for each reported column, including marketplace ownership and messaging, credential and verification audit references, purchase/dispute events, subscription references, and SI editorial/feedback references.

These indexes do not change row-level access rules or application data. They support joins and parent-row updates/deletes. Several currently appear as unused in advisor output because the project has very low test-data volume; do not remove them solely on that basis. Reassess after real usage and query-statistics accumulation.

### RLS function evaluation
Updated 21 existing RLS policies that called `auth.uid()` directly so the value is evaluated as a statement-level scalar subquery, following current Supabase guidance. The policy predicates and access intent were retained. Supabase Performance Advisor no longer reports the Auth RLS initialization-plan warning after the change.

## Findings intentionally left unchanged

- **10 multiple-permissive-policy warnings** remain across service-provider/service-offering access, professional audit visibility, listing moderation, subscription events, and purchase-request state transitions. These policies express distinct access paths. They were not merged automatically because a careless consolidation could broaden or narrow access, particularly around purchase status transitions and private credential/audit data. Review each table as a separate security design task with authenticated role tests before changing them.
- **Unused-index notices** remain. Low activity and limited test data mean index usage statistics are not yet representative. Avoid dropping indexes until production query patterns and FK maintenance needs are assessed.
- Existing security advisor findings are tracked separately: five authenticated-callable SECURITY DEFINER RPCs are intentionally used by frontend workflows and must not be disabled without redesigning those calls; leaked-password protection is unavailable on the current Free plan configuration.

## Verification

- The 22 reported foreign-key indexes were created successfully.
- The 21-policy RLS optimization migration applied successfully.
- A fresh Performance Advisor check no longer returned `unindexed_foreign_keys` or `auth_rls_initplan` findings.
- No user rows or business records were modified by these performance changes.

## Next review

Before consolidating the remaining permissive policies, build a role/action matrix for each affected table and test as anonymous, ordinary authenticated member, provider, buyer/seller, and administrator. Preserve all current business workflows and private-data boundaries.
