-- =====================================================================
-- Codigoo - Supabase schema. Run ONCE in: Supabase Dashboard > SQL Editor
-- =====================================================================

create table if not exists app_settings (key text primary key, value text not null);
insert into app_settings values ('teacher_code', 'RPL-TEACHER-2026') on conflict do nothing;
alter table app_settings enable row level security;  -- no policies: only server functions can read

create table if not exists profiles (
  id uuid primary key,  -- normally = auth.users.id; no FK so demo students (seed_demo.sql) can exist without a login
  role text not null check (role in ('student','teacher')),
  full_name text not null default '',
  username text,
  email text,
  phone text,
  gender text,
  birth_date date,
  address text,
  school text,
  major text default 'Software Engineering (RPL)',
  grade_level text,
  class_name text,
  student_id text,
  nip text,
  subjects text,
  expertise text,
  education text,
  experience_years int default 0,
  classes_taught text,
  bio text,
  streak_count int not null default 0,
  longest_streak int not null default 0,
  last_active date,
  created_at timestamptz default now()
);

create table if not exists streak_days (
  user_id uuid references profiles(id) on delete cascade,
  day date not null,
  primary key (user_id, day)
);

create table if not exists materials (
  id uuid primary key default gen_random_uuid(),
  position int not null default 0,
  code text not null,
  title text not null,
  topics text not null default '',
  content text not null default '',
  video_url text,
  pdf_url text,
  created_by uuid default auth.uid(),
  created_at timestamptz default now()
);

create table if not exists material_progress (
  user_id uuid references profiles(id) on delete cascade,
  material_id uuid references materials(id) on delete cascade,
  completed_at timestamptz default now(),
  primary key (user_id, material_id)
);

create table if not exists bp_log (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  amount int not null,
  source text not null,
  ref_id uuid,
  created_at timestamptz default now(),
  unique (user_id, source, ref_id)
);

create table if not exists tests (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('pre','post')),
  title text not null,
  description text default '',
  created_by uuid default auth.uid(),
  created_at timestamptz default now()
);

create table if not exists questions (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references tests(id) on delete cascade,
  module_id uuid references materials(id) on delete set null,
  position int not null default 0,
  prompt text not null,
  options text[] not null,
  correct_index int not null,
  explanation text default '',
  level text default 'LOTS'
);

create table if not exists attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  test_id uuid not null references tests(id) on delete cascade,
  kind text not null,
  score int not null,
  correct int not null,
  total int not null,
  is_remedial boolean not null default false,
  answers jsonb not null default '[]',
  created_at timestamptz default now()
);
create unique index if not exists attempts_one_regular on attempts(user_id, test_id) where not is_remedial;
create unique index if not exists attempts_one_remedial on attempts(user_id, test_id) where is_remedial;

create table if not exists remedial_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  test_id uuid not null references tests(id) on delete cascade,
  status text not null default 'active' check (status in ('active','used')),
  created_at timestamptz default now(),
  used_at timestamptz
);

create table if not exists projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text default '',
  due_date date,
  max_score int not null default 100,
  created_by uuid default auth.uid(),
  created_at timestamptz default now()
);

create table if not exists submissions (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references projects(id) on delete cascade,
  user_id uuid not null references profiles(id) on delete cascade,
  content text not null default '',
  submitted_at timestamptz default now(),
  score int,
  feedback text default '',
  unique (project_id, user_id)
);

-- ---------- helpers ----------
create or replace function public.is_teacher() returns boolean
language sql security definer stable set search_path = public as $$
  select exists(select 1 from profiles where id = auth.uid() and role = 'teacher');
$$;

create or replace function public.check_teacher_code(p_code text) returns boolean
language sql security definer stable set search_path = public as $$
  select exists(select 1 from app_settings where key = 'teacher_code' and value = p_code);
$$;
grant execute on function public.check_teacher_code(text) to anon, authenticated;

-- ---------- new user -> profile ----------
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare r text := coalesce(new.raw_user_meta_data->>'role', 'student'); code text;
begin
  if r = 'teacher' then
    select value into code from app_settings where key = 'teacher_code';
    if coalesce(new.raw_user_meta_data->>'teacher_code','') <> coalesce(code,'') then
      raise exception 'Invalid teacher access code';
    end if;
  else
    r := 'student';
  end if;
  insert into profiles(id, role, full_name, username, email)
  values (new.id, r, coalesce(new.raw_user_meta_data->>'full_name',''),
          nullif(new.raw_user_meta_data->>'username',''), new.email);
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- deleting an account also removes its profile (and, through cascades, all of its data)
create or replace function public.handle_user_deleted() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  delete from profiles where id = old.id;
  return old;
end $$;
drop trigger if exists on_auth_user_deleted on auth.users;
create trigger on_auth_user_deleted after delete on auth.users
  for each row execute function public.handle_user_deleted();

-- users cannot edit their own role / streak columns
create or replace function public.protect_profile() returns trigger
language plpgsql as $$
begin
  if current_user = 'authenticated' then
    new.role := old.role; new.streak_count := old.streak_count;
    new.longest_streak := old.longest_streak; new.last_active := old.last_active;
  end if;
  return new;
end $$;
drop trigger if exists protect_profile_trg on profiles;
create trigger protect_profile_trg before update on profiles for each row execute function public.protect_profile();

-- students cannot grade their own submissions
create or replace function public.protect_submission() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_teacher() then new.score := old.score; new.feedback := old.feedback; end if;
  return new;
end $$;
drop trigger if exists protect_submission_trg on submissions;
create trigger protect_submission_trg before update on submissions for each row execute function public.protect_submission();

-- ---------- streak (TikTok style, Asia/Jakarta day boundary) ----------
create or replace function public.touch_streak() returns json
language plpgsql security definer set search_path = public as $$
declare p profiles; today date := (now() at time zone 'Asia/Jakarta')::date; s int; inc boolean := false;
begin
  select * into p from profiles where id = auth.uid();
  if p.id is null then raise exception 'No profile'; end if;
  s := p.streak_count;
  if p.last_active is null or p.last_active < today - 1 then s := 1; inc := true;
  elsif p.last_active = today - 1 then s := s + 1; inc := true;
  end if;
  update profiles set streak_count = s, longest_streak = greatest(longest_streak, s), last_active = today where id = p.id;
  insert into streak_days(user_id, day) values (p.id, today) on conflict do nothing;
  return json_build_object('streak', s, 'longest', greatest(p.longest_streak, s), 'increased', inc);
end $$;

-- ---------- BP ----------
create or replace function public.complete_material(p_id uuid) returns int
language plpgsql security definer set search_path = public as $$
begin
  insert into material_progress(user_id, material_id) values (auth.uid(), p_id) on conflict do nothing;
  if found then
    insert into bp_log(user_id, amount, source, ref_id) values (auth.uid(), 5, 'material', p_id) on conflict do nothing;
  end if;
  return (select coalesce(sum(amount),0) from bp_log where user_id = auth.uid());
end $$;

create or replace function public.bp_balance() returns int
language sql security definer stable set search_path = public as $$
  select coalesce(sum(amount),0)::int from bp_log where user_id = auth.uid();
$$;

-- lowest post-test score (< 100) that has not had a remedial yet
create or replace function public.remedial_candidate() returns json
language plpgsql security definer set search_path = public as $$
declare r record;
begin
  select t.id, t.title, max(a.score) as best into r
  from tests t join attempts a on a.test_id = t.id and a.user_id = auth.uid()
  where t.kind = 'post'
    and not exists (select 1 from attempts x where x.user_id = auth.uid() and x.test_id = t.id and x.is_remedial)
  group by t.id, t.title
  having max(a.score) < 100
  order by max(a.score) asc, t.title asc
  limit 1;
  if r.id is null then return null; end if;
  return json_build_object('test_id', r.id, 'title', r.title, 'score', r.best);
end $$;

create or replace function public.redeem_remedial() returns json
language plpgsql security definer set search_path = public as $$
declare c json; bal int; tk uuid;
begin
  if exists (select 1 from remedial_tickets where user_id = auth.uid() and status = 'active') then
    raise exception 'You already have an active remedial ticket';
  end if;
  select coalesce(sum(amount),0) into bal from bp_log where user_id = auth.uid();
  if bal < 100 then raise exception 'You need 100 BP to redeem a ticket'; end if;
  c := public.remedial_candidate();
  if c is null then raise exception 'No post test needs remedial'; end if;
  insert into remedial_tickets(user_id, test_id) values (auth.uid(), (c->>'test_id')::uuid) returning id into tk;
  insert into bp_log(user_id, amount, source, ref_id) values (auth.uid(), -100, 'redeem', tk);
  return json_build_object('ticket_id', tk, 'test_id', c->>'test_id', 'title', c->>'title', 'score', (c->>'score')::int);
end $$;

-- ---------- scoring is done on the server ----------
create or replace function public.submit_attempt(p_test uuid, p_answers jsonb, p_remedial boolean default false) returns json
language plpgsql security definer set search_path = public as $$
declare t tests; tk remedial_tickets; item jsonb; q questions; total int := 0; ok int := 0;
        sc int; aid uuid; det jsonb := '[]'::jsonb; expected int; good boolean; bp int := 0;
begin
  select * into t from tests where id = p_test;
  if t.id is null then raise exception 'Test not found'; end if;
  if p_remedial then
    if t.kind <> 'post' then raise exception 'Remedial is only for post tests'; end if;
    select * into tk from remedial_tickets where user_id = auth.uid() and test_id = p_test and status = 'active' limit 1;
    if tk.id is null then raise exception 'No active remedial ticket for this test'; end if;
  elsif exists (select 1 from attempts where user_id = auth.uid() and test_id = p_test and not is_remedial) then
    raise exception 'You have already taken this test';
  end if;
  expected := least(5, (select count(*) from questions where test_id = p_test));
  for item in select * from jsonb_array_elements(p_answers) loop
    select * into q from questions where id = (item->>'q')::uuid and test_id = p_test;
    if q.id is not null then
      total := total + 1;
      good := (item->>'a')::int = q.correct_index;
      if good then ok := ok + 1; end if;
      det := det || jsonb_build_array(jsonb_build_object('q', q.id, 'a', (item->>'a')::int, 'ok', good, 'm', q.module_id));
    end if;
  end loop;
  if total < expected or total = 0 then raise exception 'Please answer all questions'; end if;
  sc := round(ok * 100.0 / total);
  insert into attempts(user_id, test_id, kind, score, correct, total, is_remedial, answers)
  values (auth.uid(), p_test, t.kind, sc, ok, total, p_remedial, det) returning id into aid;
  if p_remedial then
    update remedial_tickets set status = 'used', used_at = now() where id = tk.id;
  else
    -- BP reward for finishing a test (first attempt only): pre test +30, post test +50
    bp := case when t.kind = 'pre' then 35 else 40 end;
    insert into bp_log(user_id, amount, source, ref_id) values (auth.uid(), bp, t.kind || '_test', p_test) on conflict do nothing;
  end if;
  return json_build_object('attempt_id', aid, 'score', sc, 'correct', ok, 'total', total, 'bp_awarded', bp);
end $$;

-- ---------- Row Level Security ----------
alter table profiles enable row level security;
alter table streak_days enable row level security;
alter table materials enable row level security;
alter table material_progress enable row level security;
alter table bp_log enable row level security;
alter table tests enable row level security;
alter table questions enable row level security;
alter table attempts enable row level security;
alter table remedial_tickets enable row level security;
alter table projects enable row level security;
alter table submissions enable row level security;

create policy "profiles read" on profiles for select to authenticated using (id = auth.uid() or public.is_teacher());
create policy "profiles update own" on profiles for update to authenticated using (id = auth.uid());
create policy "streak read" on streak_days for select to authenticated using (user_id = auth.uid() or public.is_teacher());
create policy "materials read" on materials for select to authenticated using (true);
create policy "materials write" on materials for all to authenticated using (public.is_teacher()) with check (public.is_teacher());
create policy "progress read" on material_progress for select to authenticated using (user_id = auth.uid() or public.is_teacher());
create policy "bp read" on bp_log for select to authenticated using (user_id = auth.uid() or public.is_teacher());
create policy "tests read" on tests for select to authenticated using (true);
create policy "tests write" on tests for all to authenticated using (public.is_teacher()) with check (public.is_teacher());
create policy "questions read" on questions for select to authenticated using (true);
create policy "questions write" on questions for all to authenticated using (public.is_teacher()) with check (public.is_teacher());
create policy "attempts read" on attempts for select to authenticated using (user_id = auth.uid() or public.is_teacher());
create policy "tickets read" on remedial_tickets for select to authenticated using (user_id = auth.uid() or public.is_teacher());
create policy "projects read" on projects for select to authenticated using (true);
create policy "projects write" on projects for all to authenticated using (public.is_teacher()) with check (public.is_teacher());
create policy "subs read" on submissions for select to authenticated using (user_id = auth.uid() or public.is_teacher());
create policy "subs insert" on submissions for insert to authenticated with check (user_id = auth.uid());
create policy "subs update" on submissions for update to authenticated using (user_id = auth.uid() or public.is_teacher());

-- ---------- storage bucket for teacher-uploaded PDFs ----------
insert into storage.buckets (id, name, public) values ('materials', 'materials', true) on conflict do nothing;
create policy "pdf public read" on storage.objects for select using (bucket_id = 'materials');
create policy "pdf teacher insert" on storage.objects for insert to authenticated with check (bucket_id = 'materials' and public.is_teacher());
create policy "pdf teacher update" on storage.objects for update to authenticated using (bucket_id = 'materials' and public.is_teacher());
create policy "pdf teacher delete" on storage.objects for delete to authenticated using (bucket_id = 'materials' and public.is_teacher());
