-- Aanvullende beveiliging december 2026.
-- Toegepast op productie via Supabase-migratie beveiliging_functierechten_2026_12.
-- Tijdslotberekeningen lopen via /api/timeslots met server-side service-role.
alter function public.set_updated_at() set search_path = pg_catalog, pg_temp;
revoke execute on function public.get_available_slots(date) from public, anon, authenticated;
revoke execute on function public.get_slot_occupancy(date, time) from public, anon, authenticated;
grant execute on function public.get_available_slots(date) to service_role;
grant execute on function public.get_slot_occupancy(date, time) to service_role;
-- Authenticated RLS-policies gebruiken is_admin(); die toegang behouden.
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated, service_role;
