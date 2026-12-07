# COW PMR Performance

Serve this directory with a static web server and open `index.html`. Sign in with an existing Supabase email and password account assigned to at least one region in `public.pmr_region_members`.

The dashboard shows October and November 2026 ETL results by region and district, November audit and work-order compliance, corrective actions and the ETL approval workflow.

- ETL pass rate is PASS divided by PASS + FAIL. OFF-AIR, blank and other results have separate counts.
- Work-order closure is closed work orders divided by planned work orders. Findings verification is the share of findings marked Verified closed.
- The November compliance ETL extract is retained as a source snapshot. The monthly rollups use the dedicated October and November exports to avoid overlap.
- The dashboard is read-only. Existing region memberships control read access through Supabase row-level security. Original ETL exports and the source dashboard notes are available to database administrators.

The migration in `supabase/migrations/` defines the tables and views. It expects the existing `public.pmr_region_members` table. The October and November import is a one-time snapshot.
