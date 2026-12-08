# COW PMR Performance

Open the [PMR workspace](https://bannaga-abdalmuhsin.github.io/cow-pmr/) and sign in with an existing Supabase account assigned to a region in `public.pmr_region_members`.

- The month picker controls ETL performance, the ETL register and equipment findings. **All months** combines the available reporting months.
- ETL pass rate is PASS divided by PASS + FAIL. OFF-AIR, blank and other results have separate counts. The register uses the October and November 2026 ETL exports. The overlapping compliance extract is kept as a source snapshot.
- The regional equipment tracker uses the existing `public.pmr_findings` records. Use it to update resolution status, mitigation target date and the action plan. A finding requires an action plan before it can be closed. Existing regional access policies also apply to edits.
- Findings explicitly marked CAPEX are assigned to stc. Findings explicitly marked OPEX are assigned to ACES. Other findings remain in the equipment tracker.
- The equipment chart shows open findings across Gen, DC, HVAC, AC, FACP and SACP. One multi-equipment finding can appear on several axes.
- November audit results, work-order closure and audit findings are available under Compliance and Audit Findings.

The Supabase migrations in `supabase/migrations/` define the ETL reporting tables, views and register function. The report imports are snapshots.
