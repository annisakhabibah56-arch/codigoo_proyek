-- =====================================================================
-- Codigoo - FULL RESET.  Run in Supabase Dashboard > SQL Editor.
-- Deletes ALL accounts and ALL app data/tables, so schema.sql can be run fresh.
-- Afterwards run, in this order:  1) schema.sql   2) seed.sql
-- Then register again (Student / Teacher).
-- =====================================================================

-- 1. delete every account (profiles are removed through ON DELETE CASCADE)
delete from auth.users;

-- 2. remove trigger, storage policies, tables and functions of the old version
drop trigger if exists on_auth_user_created on auth.users;
drop trigger if exists on_auth_user_deleted on auth.users;

drop policy if exists "pdf public read"    on storage.objects;
drop policy if exists "pdf teacher insert" on storage.objects;
drop policy if exists "pdf teacher update" on storage.objects;
drop policy if exists "pdf teacher delete" on storage.objects;

drop table if exists submissions, projects, remedial_tickets, attempts, questions, tests,
                     bp_log, material_progress, materials, streak_days, profiles, app_settings cascade;

do $$
declare r record;
begin
  for r in
    select p.oid::regprocedure as sig
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in ('handle_user_deleted','is_teacher','check_teacher_code','handle_new_user','protect_profile','protect_submission',
                        'touch_streak','complete_material','bp_balance','remedial_candidate','redeem_remedial','submit_attempt')
  loop
    execute 'drop function if exists ' || r.sig || ' cascade';
  end loop;
end $$;

-- 3. make PostgREST forget the old structure
notify pgrst, 'reload schema';
