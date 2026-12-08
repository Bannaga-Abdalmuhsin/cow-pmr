create or replace function public.pmr_etl_register(
  p_month text default null, p_region text default null, p_district text default null,
  p_site text default null, p_result text default null, p_offset integer default 0
)
returns table (
  month text, source_row integer, region text, district text, site text, result text,
  request_id text, task_id text, etl_id text, equipment text, service_request text,
  scheduled_at text, completed_at text, task_status text
)
language sql stable security definer set search_path = ''
as $$
  select m.month, s.source_row, upper(trim(s.region)), d.district, s.site, e.result,
         s.fields->>'Request ID', s.fields->>'Task ID', s.fields->>'ETL #',
         s.fields->>'Equipment', s.fields->>'Service Request',
         s.fields->>'Scheduled  Dt & Time', s.fields->>'Req Completion Dt & Time',
         s.fields->>'Task Status'
  from (values ('2026-10','Oct ETL Source'),('2026-11','Nov ETL Source')) m(month, source_tab)
  join public.pmr_etl_source_rows s on s.source_tab=m.source_tab
  cross join lateral (select regexp_replace(upper(trim(s.district)), '[^A-Z0-9]+', '_', 'g') as code) n
  cross join lateral (select case when n.code='NORTHERN_BORDER' then 'NORTHERN_BORDERS' else n.code end as district) d
  cross join lateral (select coalesce(nullif(regexp_replace(upper(trim(s.result)), '[^A-Z0-9]+', '_', 'g'), ''), 'BLANK') as result) e
  where exists (
    select 1 from public.pmr_region_members u
    where u.user_id=(select auth.uid()) and upper(trim(u.region))=upper(trim(s.region))
  )
    and (p_month is null or m.month=p_month)
    and (p_region is null or upper(trim(s.region))=p_region)
    and (p_district is null or d.district=p_district)
    and (p_site is null or position(upper(trim(p_site)) in upper(s.site))>0)
    and (p_result is null or e.result=p_result)
  order by m.month desc, s.source_row
  limit 51 offset greatest(coalesce(p_offset,0),0)
$$;
revoke all on function public.pmr_etl_register(text,text,text,text,text,integer) from public, anon, authenticated;
grant execute on function public.pmr_etl_register(text,text,text,text,text,integer) to authenticated;
notify pgrst, 'reload schema';
