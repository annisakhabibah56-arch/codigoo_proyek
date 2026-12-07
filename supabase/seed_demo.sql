-- =====================================================================
-- Codigoo - DEMO DATA. Run AFTER schema.sql and seed.sql (safe to run again).
-- Creates 12 students with complete profiles, streaks, studied modules,
-- pre test / post test attempts, BP, and project submissions, so the teacher
-- sees Reports, analytics and student lists immediately (no manual input).
-- Demo students have no login (they are data only). Real users register as usual.
-- =====================================================================

-- extra projects (seed.sql already has the portfolio project)
insert into projects (id, title, description, due_date, max_score) values
('40000000-0000-0000-0000-000000000002', 'Student Database (SQL)',
 'Design a relational database for a school: students, classes and enrollments. Submit your CREATE TABLE statements and three JOIN queries.', current_date + 21, 100),
('40000000-0000-0000-0000-000000000003', 'Mini REST API',
 'Build a small REST API with GET, POST and DELETE for a "todo" resource. Submit a repository link and a short README.', current_date + 30, 100)
on conflict (id) do nothing;

do $$
declare
  names   text[] := array['Aditya Pratama','Bunga Lestari','Citra Maharani','Dimas Saputra','Eka Wulandari','Fajar Nugroho',
                          'Gita Permata','Hendra Wijaya','Indah Safitri','Joko Susilo','Kirana Putri','Lukman Hakim'];
  genders text[] := array['Male','Female','Female','Male','Female','Male','Female','Male','Female','Male','Female','Male'];
  classes text[] := array['X RPL 1','X RPL 2','XI RPL 1','XI RPL 2','XII RPL 1'];
  skill   int[]  := array[95,85,75,60,45,90,70,55,80,35,65,0];   -- % chance of a correct answer; 0 = has not started
  feedbacks text[] := array['Great structure and clean code. Keep it up!','Good effort. Please add more comments and test your queries.',
                            'Solid work. Next time, handle error cases too.','Nice idea, but the layout is not responsive yet.'];
  today date := (now() at time zone 'Asia/Jakarta')::date;
  i int; v_id uuid; v_skill int; v_cls text; v_streak int; v_mods int; v_last date;
  m record; t record; p record; n int;
begin
  -- idempotent: remove previous demo students (cascades to their progress, attempts, BP, submissions)
  delete from profiles where id::text like '30000000-%';

  for i in 1..12 loop
    v_id    := ('30000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid;
    v_skill := skill[i];
    v_cls   := classes[1 + (i % 5)];
    v_streak := case when v_skill = 0 then 0 else 1 + (i * 3) % 11 end;
    v_last  := today - (i % 3);
    v_mods  := least(5, v_skill / 20);

    insert into profiles (id, role, full_name, username, email, phone, gender, birth_date, address, school, grade_level,
                          class_name, student_id, bio, streak_count, longest_streak, last_active, created_at)
    values (v_id, 'student', names[i], lower(split_part(names[i], ' ', 1)) || i,
            lower(split_part(names[i], ' ', 1)) || i || '@demo.codigoo.app',
            '0812' || lpad((34560000 + i * 1117)::text, 8, '0'), genders[i],
            date '2008-01-15' + (i * 37), 'Jl. Merdeka No. ' || (10 + i) || ', Surabaya', 'SMK Negeri Contoh',
            split_part(v_cls, ' ', 1), v_cls, '2026' || lpad(i::text, 4, '0'),
            'I like building websites and learning how apps work.',
            v_streak, greatest(v_streak, v_streak + (i % 4)), case when v_skill = 0 then null else v_last end,
            now() - (interval '1 day' * (20 - i)));

    -- streak history
    for n in 0..v_streak - 1 loop
      insert into streak_days (user_id, day) values (v_id, v_last - n) on conflict do nothing;
    end loop;

    -- modules studied (+5 BP each)
    for m in select id from materials order by position limit v_mods loop
      insert into material_progress (user_id, material_id, completed_at)
        values (v_id, m.id, now() - (interval '1 day' * (i % 7))) on conflict do nothing;
      insert into bp_log (user_id, amount, source, ref_id) values (v_id, 5, 'material', m.id) on conflict do nothing;
    end loop;

    -- pre test (+35 BP) and post tests (+40 BP); every student with skill > 0 does the pre test,
    -- the first post test needs skill >= 40, the second one skill >= 60
    for t in select id, kind from tests order by created_at, title loop
      if v_skill = 0 then continue; end if;
      if t.kind = 'post' and v_skill < case when t.id = '20000000-0000-0000-0000-0000000000a2' then 40 else 60 end then
        continue;
      end if;

      with qa as (
        select q.id, q.module_id, q.correct_index,
               (abs(hashtext(v_id::text || q.id::text)::bigint) % 100) < v_skill as good
        from questions q where q.test_id = t.id
      ), qb as (
        select id, module_id, good,
               case when good then correct_index else (correct_index + 1 + abs(hashtext(id::text)::bigint) % 3) % 4 end as a
        from qa
      )
      insert into attempts (user_id, test_id, kind, score, correct, total, answers, created_at)
      select v_id, t.id, t.kind,
             round(100.0 * count(*) filter (where good) / count(*))::int,
             (count(*) filter (where good))::int, count(*)::int,
             jsonb_agg(jsonb_build_object('q', id, 'a', a, 'ok', good, 'm', module_id)),
             now() - (interval '1 day' * (i % 6))
      from qb
      having count(*) > 0
      on conflict do nothing;

      insert into bp_log (user_id, amount, source, ref_id)
        values (v_id, case when t.kind = 'pre' then 35 else 40 end, t.kind || '_test', t.id) on conflict do nothing;
    end loop;

    -- project submissions (about half of them graded)
    if v_skill >= 45 then
      for p in select id, max_score from projects order by created_at, title limit 1 + (v_skill / 40) loop
        insert into submissions (project_id, user_id, content, submitted_at, score, feedback)
        values (p.id, v_id,
                'https://github.com/' || lower(split_part(names[i], ' ', 1)) || i || '/' || 'rpl-project',
                now() - (interval '1 day' * (i % 5)),
                case when i % 2 = 0 then round(p.max_score * (v_skill + 5) / 100.0)::int else null end,
                case when i % 2 = 0 then feedbacks[1 + (i % 4)] else '' end)
        on conflict (project_id, user_id) do nothing;
      end loop;
    end if;
  end loop;
end $$;
