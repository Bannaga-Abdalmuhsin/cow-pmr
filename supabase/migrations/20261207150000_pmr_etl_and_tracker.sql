create table if not exists public.pmr_etl_site_counts (
 month text not null, region text not null, district text not null, site text not null,
 pass integer not null check(pass >= 0), fail integer not null check(fail >= 0),
 off_air integer not null check(off_air >= 0), blank integer not null check(blank >= 0),
 other integer not null check(other >= 0), primary key(month,region,district,site)
);
create table if not exists public.pmr_etl_compliance (
 region text not null, district text not null, phase_1_audit numeric,
 phase_2_audit numeric, change_pp numeric, planned_wo integer, closed_wo integer,
 wo_closure numeric, verified_etls integer, phase_1_closed numeric, phase_2_closed numeric,
 all_findings_closed numeric, verified_complete numeric, pending_validation numeric,
 primary key(region,district)
);
create table if not exists public.pmr_etl_tracker (
 region text not null, district text not null, phase integer not null, finding text not null,
 corrective_action text, owner_role text, target_date date, expected_evidence text,
 district_update text, status text, evidence text, approval_reference text, counted_status text,
 primary key(region,district,phase,finding)
);
create table if not exists public.pmr_etl_approval_workflow (
 step integer primary key, role text, required_check text, record_retained text
);
create or replace view public.pmr_etl_district_performance with (security_invoker=true) as
 select month,region,district,sum(pass) as pass,sum(fail) as fail,sum(off_air) as off_air,
        sum(blank) as blank,sum(other) as other,
        sum(pass)::numeric/nullif(sum(pass)+sum(fail),0) as pass_rate
 from public.pmr_etl_site_counts group by month,region,district;
create or replace view public.pmr_etl_regional_performance with (security_invoker=true) as
 select month,region,sum(pass) as pass,sum(fail) as fail,sum(off_air) as off_air,
        sum(blank) as blank,sum(other) as other,
        sum(pass)::numeric/nullif(sum(pass)+sum(fail),0) as pass_rate
 from public.pmr_etl_site_counts group by month,region;
do $$
declare t text;
begin
 foreach t in array array['pmr_etl_site_counts','pmr_etl_compliance','pmr_etl_tracker','pmr_etl_approval_workflow'] loop
 execute format('alter table public.%I enable row level security',t);
 execute format('revoke all on public.%I from anon, authenticated',t);
 execute format('grant select on public.%I to authenticated',t);
 if t='pmr_etl_approval_workflow' then
 execute format('create policy pmr_member_read on public.%I for select to authenticated using (exists (select 1 from public.pmr_region_members m where m.user_id=(select auth.uid())))',t);
 else
 execute format('create policy pmr_member_read on public.%I for select to authenticated using (region in (select upper(m.region) from public.pmr_region_members m where m.user_id=(select auth.uid())))',t);
 end if;
 execute format('comment on table public.%I is %L',t,'PMR ETL and tracker');
 end loop;
end $$;
revoke all on public.pmr_etl_regional_performance,public.pmr_etl_district_performance from anon, authenticated;
grant select on public.pmr_etl_regional_performance,public.pmr_etl_district_performance to authenticated;
create table if not exists public.pmr_etl_source_rows (
 source_tab text not null, source_row integer not null, region text, district text, site text,
 result text, fields jsonb not null, primary key(source_tab,source_row)
);
create index if not exists pmr_etl_source_scope on public.pmr_etl_source_rows(source_tab,region,district,site);
alter table public.pmr_etl_source_rows enable row level security;
revoke all on public.pmr_etl_source_rows from anon, authenticated;
comment on table public.pmr_etl_source_rows is 'PMR ETL and tracker: original ETL export rows and overlapping compliance ETL extract.';
create table if not exists public.pmr_etl_progress_source (
 source_row integer primary key, fields jsonb not null
);
alter table public.pmr_etl_progress_source enable row level security;
revoke all on public.pmr_etl_progress_source from anon, authenticated;
comment on table public.pmr_etl_progress_source is 'PMR ETL and tracker: source compliance dashboard and validation notes.';
