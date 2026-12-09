-- Alleen-lezen controle op aanwijzingen voor eerder misbruik. Geeft uitsluitend aantallen en tijdstippen, geen namen,
-- e-mailadressen of telefoonnummers. Uitvoeren in Supabase › SQL Editor.

-- A. Accounts die geen beheerder zijn (aanwijzing dat openbare registratie is gebruikt). Verwacht: 0 rijen of alleen bekende accounts.
select count(*) as accounts_zonder_beheerdersrol, min(created_at) as eerste, max(created_at) as laatste
from auth.users u
where not exists (select 1 from public.admin_users a where a.id = u.id);

-- B. Beheerders: aantal en laatste login (vergelijk met wie beheerder hoort te zijn).
select count(*) as beheerders, count(*) filter (where is_active) as actief from public.admin_users;

-- C. Reserveringen met een handmatig bewerkingsspoor in admin_notes (alleen aantal en periode).
select count(*) as met_notitie, min(updated_at) as eerste, max(updated_at) as laatste
from public.car_reservations where admin_notes is not null and admin_notes <> '';

-- D. Reserveringen/bijdragen/aanmeldingen die na afloop van de actie (11-07-2026) zijn aangemaakt (de routes zijn dan gesloten).
select 'reserveringen' as bron, count(*) as aantal, min(created_at) as eerste, max(created_at) as laatste
from public.car_reservations where created_at > timestamptz '2026-07-12'
union all
select 'aanmeldingen vrijwilligers', count(*), min(created_at), max(created_at)
from public.volunteer_signups where created_at > timestamptz '2026-07-12'
union all
select 'bijdragen', count(*), min(created_at), max(created_at)
from public.contribution_signups where created_at > timestamptz '2026-07-12';

-- E. Verstuurde mails per maand en status (piek of veel 'failed' wijst op misbruik van de mailroutes).
select date_trunc('month', created_at) as maand, status, count(*) as aantal
from public.email_logs group by 1, 2 order by 1 desc, 2;

-- F. Auditlog per actie (alleen aantallen).
select action, count(*) as aantal, max(created_at) as laatste from public.audit_logs group by 1 order by 3 desc;

-- G. Staan de beveiligingsinstellingen goed? Verwacht: geen rij voor anon_insert_*; search_path gezet op de drie functies.
select policyname, tablename from pg_policies where schemaname = 'public' and policyname like 'anon_insert_%';
select p.proname, p.proconfig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public' and p.proname in ('is_admin', 'get_slot_occupancy', 'get_available_slots');
