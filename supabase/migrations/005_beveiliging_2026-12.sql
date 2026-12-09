-- Beveiligingsherstel december 2026 (idempotent; veilig om opnieuw te draaien).
-- Uitvoeren in Supabase › SQL Editor. Raakt geen gegevens, alleen policies en functie-instellingen.
--
-- 1. De drie publieke INSERT-policies vervallen. Alle publieke formulieren lopen via de API-routes met de service-role-client
--    (die RLS omzeilt); geen enkele pagina schrijft met de anon-sleutel naar deze tabellen. Met de policies kon iedereen met de
--    publieke sleutel rechtstreeks rijen toevoegen (met zelfgekozen status, payment_status en admin_notes), buiten de
--    "gesloten"-blokkade en capaciteitscontrole om.
drop policy if exists "anon_insert_reservations"  on public.car_reservations;
drop policy if exists "anon_insert_volunteers"    on public.volunteer_signups;
drop policy if exists "anon_insert_contributions" on public.contribution_signups;

-- 2. Vaste search_path voor de security definer-functies (voorkomt dat een object in een ander schema ze kaapt).
alter function public.is_admin()                          set search_path = public, pg_temp;
alter function public.get_slot_occupancy(date, time)      set search_path = public, pg_temp;
alter function public.get_available_slots(date)           set search_path = public, pg_temp;
