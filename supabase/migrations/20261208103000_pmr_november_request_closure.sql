create or replace function public.pmr_november_request_closure(p_region text default null,p_district text default null)
returns table(exported bigint, closed bigint)
language sql stable security definer set search_path=''
as $$
 select count(*),count(*) filter (where r.is_closed)
 from (
   select s.fields->>'Request ID' as request_id,
          bool_and(coalesce(upper(trim(s.fields->>'Request Status'))='CLOSED',false)) as is_closed
   from public.pmr_etl_source_rows s
   cross join lateral (select regexp_replace(upper(trim(s.district)),'[^A-Z0-9]+','_','g') as code) d
   where s.source_tab='Nov ETL Source' and nullif(trim(s.fields->>'Request ID'),'') is not null
     and exists (select 1 from public.pmr_region_members m where m.user_id=(select auth.uid()) and upper(trim(m.region))=upper(trim(s.region)))
     and (p_region is null or upper(trim(s.region))=p_region)
     and (p_district is null or case when d.code='NORTHERN_BORDER' then 'NORTHERN_BORDERS' else d.code end=p_district)
   group by s.fields->>'Request ID'
 ) r
$$;
revoke all on function public.pmr_november_request_closure(text,text) from public,anon,authenticated;
grant execute on function public.pmr_november_request_closure(text,text) to authenticated;
notify pgrst,'reload schema';