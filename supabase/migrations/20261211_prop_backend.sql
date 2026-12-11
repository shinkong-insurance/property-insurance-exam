-- ============================================================
-- 產險考照練功房（PROP）後台：比照 INV 投資型站（Supabase 免費方案、獨立組織）
--
-- 學員：首頁填「單位＋員編＋姓名」登入（三欄相同＝同一人），不需授權碼。
-- 紀錄：每題作答、模擬考成績、每日開站次數 → 上傳到本資料庫。
-- 後台：admin.html（Supabase Auth 管理員）看使用次數、練習統計、學員列表。
--
-- 權限設計（與 LIFE / FX / INV 2026-11-25 版相同精神）：
--   * 學員端（anon key）不能直接讀寫任何資料表，只能呼叫 prop_login / prop_ping /
--     prop_log / keepalive 四個函數；看不到別人的資料。
--   * 後台管理員以 is_exam_admin() 判斷 Email，可讀全部、可停用／刪除學員。
--
-- 套用方式：Supabase Dashboard → SQL Editor → 貼上整份 → Run（可重複執行）。
-- 回滾：本檔最下方。
-- ============================================================

-- ---------- 資料表 ----------
create table if not exists public.students (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  unit_name    text not null,
  employee_id  text not null,
  is_active    boolean not null default true,
  login_count  integer not null default 0,
  notes        text,
  created_at   timestamptz not null default now(),
  last_seen_at timestamptz
);
-- 單位＋員編＋姓名 三欄相同＝同一人（資料庫層級保證不重複）
create unique index if not exists students_identity_uq
  on public.students (employee_id, unit_name, name);

-- 每個學員每台裝置一筆；id 就是發給前端的登入憑證（token）
create table if not exists public.student_sessions (
  id           uuid primary key default gen_random_uuid(),
  student_id   uuid not null references public.students(id) on delete cascade,
  device_id    text not null,
  user_agent   text,
  created_at   timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  unique (student_id, device_id)
);

-- 每題作答紀錄（client_id 由前端產生，重送不會重複計算）
create table if not exists public.answer_logs (
  id          bigint generated always as identity primary key,
  student_id  uuid not null references public.students(id) on delete cascade,
  client_id   text not null,
  question_id integer not null,
  category    text not null,
  mode        text not null,
  is_correct  boolean not null,
  answered_at timestamptz not null,
  created_at  timestamptz not null default now(),
  unique (student_id, client_id)
);
create index if not exists answer_logs_answered_at_idx on public.answer_logs (answered_at);
create index if not exists answer_logs_question_idx    on public.answer_logs (question_id);

-- 模擬考成績
create table if not exists public.exam_records (
  id         bigint generated always as identity primary key,
  student_id uuid not null references public.students(id) on delete cascade,
  client_id  text not null,
  kind       text not null,          -- full / practical / regulation
  label      text,
  score      integer not null,
  max_score  integer not null,
  correct    integer not null,
  total      integer not null,
  passed     boolean not null,
  subjects   jsonb,
  taken_at   timestamptz not null,
  created_at timestamptz not null default now(),
  unique (student_id, client_id)
);
create index if not exists exam_records_taken_at_idx on public.exam_records (taken_at);

-- 每日使用（visits＝當天開站／登入次數，以台灣日期計）
create table if not exists public.daily_activity (
  student_id uuid not null references public.students(id) on delete cascade,
  day        date not null,
  visits     integer not null default 0,
  primary key (student_id, day)
);
create index if not exists daily_activity_day_idx on public.daily_activity (day);

-- ---------- 工具函數 ----------
create or replace function public.prop_today()
returns date language sql stable set search_path = public as $$
  select (now() at time zone 'Asia/Taipei')::date;
$$;

-- 去頭尾空白、全形空白轉半形、連續空白合併成一個
create or replace function public.prop_clean(p text)
returns text language sql immutable set search_path = public as $$
  select btrim(regexp_replace(replace(coalesce(p, ''), chr(12288), ' '), '\s+', ' ', 'g'));
$$;

create or replace function public.is_exam_admin()
returns boolean language sql stable set search_path = public as $$
  select coalesce(auth.jwt() ->> 'email', '') in ('admin@shinkong.edu.tw');
$$;

-- token → 學員（只回傳仍在使用中的學員）；內部用
create or replace function public.prop_session_student(p_token uuid)
returns table (student_id uuid, is_active boolean)
language sql stable security definer set search_path = public as $$
  select s.id, s.is_active
    from public.student_sessions ss
    join public.students s on s.id = ss.student_id
   where ss.id = p_token;
$$;

-- ---------- 學員端函數 ----------
create or replace function public.prop_login(
  p_name text, p_unit text, p_employee_id text, p_device text, p_user_agent text default null)
returns json language plpgsql security definer set search_path = public as $$
declare
  v_name text := public.prop_clean(p_name);
  v_unit text := public.prop_clean(p_unit);
  v_emp  text := upper(replace(public.prop_clean(p_employee_id), ' ', ''));
  v_student record;
  v_token uuid;
begin
  if p_device is null or length(p_device) < 4 or length(p_device) > 100 then
    return json_build_object('result', 'error');
  end if;
  if length(v_unit) < 1 or length(v_unit) > 40 then
    return json_build_object('result', 'invalid', 'field', 'unit');
  end if;
  if v_emp !~ '^[A-Z0-9-]{1,20}$' then
    return json_build_object('result', 'invalid', 'field', 'employee_id');
  end if;
  if length(v_name) < 1 or length(v_name) > 30 then
    return json_build_object('result', 'invalid', 'field', 'name');
  end if;

  insert into public.students (name, unit_name, employee_id)
  values (v_name, v_unit, v_emp)
  on conflict (employee_id, unit_name, name) do update set name = excluded.name
  returning id, is_active into v_student;

  if not v_student.is_active then
    return json_build_object('result', 'disabled');
  end if;

  insert into public.student_sessions (student_id, device_id, user_agent)
  values (v_student.id, p_device, left(p_user_agent, 300))
  on conflict (student_id, device_id)
    do update set last_seen_at = now(), user_agent = excluded.user_agent
  returning id into v_token;

  update public.students
     set login_count = login_count + 1, last_seen_at = now()
   where id = v_student.id;

  insert into public.daily_activity (student_id, day, visits)
  values (v_student.id, public.prop_today(), 1)
  on conflict (student_id, day) do update set visits = daily_activity.visits + 1;

  return json_build_object(
    'result', 'success', 'token', v_token,
    'name', v_name, 'unit_name', v_unit, 'employee_id', v_emp);
end;
$$;

-- 每次開站呼叫一次：記錄使用次數，並回報帳號狀態
create or replace function public.prop_ping(p_token uuid)
returns json language plpgsql security definer set search_path = public as $$
declare
  v record;
begin
  select * into v from public.prop_session_student(p_token);
  if not found then return json_build_object('result', 'invalid'); end if;
  if not v.is_active then return json_build_object('result', 'disabled'); end if;

  update public.student_sessions set last_seen_at = now() where id = p_token;
  update public.students set last_seen_at = now() where id = v.student_id;
  insert into public.daily_activity (student_id, day, visits)
  values (v.student_id, public.prop_today(), 1)
  on conflict (student_id, day) do update set visits = daily_activity.visits + 1;
  return json_build_object('result', 'ok');
end;
$$;

-- 批次上傳作答與模擬考紀錄
--   p_answers: [{"id":"<client_id>","q":123,"c":"火災保險","m":"practice","ok":true,"t":1765400000000}, ...]（每次最多 500 筆）
--   p_exams:   [{"id":"<client_id>","kind":"full","label":"…","score":150,"max":200,"correct":..,"total":..,"passed":true,"subjects":[..],"t":..}]（最多 20 筆）
create or replace function public.prop_log(p_token uuid, p_answers jsonb default '[]', p_exams jsonb default '[]')
returns json language plpgsql security definer set search_path = public as $$
declare
  v record;
  n_ans int := 0;
  n_exam int := 0;
  lo timestamptz := now() - interval '90 days';
  hi timestamptz := now() + interval '1 day';
begin
  select * into v from public.prop_session_student(p_token);
  if not found then return json_build_object('result', 'invalid'); end if;
  if not v.is_active then return json_build_object('result', 'disabled'); end if;

  if jsonb_typeof(p_answers) = 'array' then
    with src as (
      select e from jsonb_array_elements(p_answers) with ordinality as a(e, i) where i <= 500
    ), ok as (
      select left(e->>'id', 64) as cid,
             (e->>'q')::int as q,
             left(e->>'c', 20) as c,
             left(coalesce(e->>'m', 'practice'), 30) as m,
             (e->>'ok')::boolean as good,
             to_timestamp((e->>'t')::double precision / 1000) as t
        from src
       where jsonb_typeof(e) = 'object'
         and coalesce(e->>'id', '') <> ''
         and e->>'q' ~ '^[0-9]{1,6}$'
         and coalesce(e->>'c', '') <> ''
         and e->>'ok' in ('true', 'false')
         and e->>'t' ~ '^[0-9]{10,14}$'
    ), ins as (
      insert into public.answer_logs (student_id, client_id, question_id, category, mode, is_correct, answered_at)
      select v.student_id, cid, q, c, m, good, case when t between lo and hi then t else now() end
        from ok
      on conflict (student_id, client_id) do nothing
      returning 1
    )
    select count(*) into n_ans from ins;
  end if;

  if jsonb_typeof(p_exams) = 'array' then
    with src as (
      select e from jsonb_array_elements(p_exams) with ordinality as a(e, i) where i <= 20
    ), ok as (
      select left(e->>'id', 64) as cid, left(e->>'kind', 20) as kind, left(e->>'label', 40) as label,
             (e->>'score')::int as score, (e->>'max')::int as mx,
             (e->>'correct')::int as correct, (e->>'total')::int as total,
             (e->>'passed')::boolean as passed,
             case when jsonb_typeof(e->'subjects') = 'array' and length((e->'subjects')::text) < 4000
                  then e->'subjects' end as subjects,
             to_timestamp((e->>'t')::double precision / 1000) as t
        from src
       where jsonb_typeof(e) = 'object'
         and coalesce(e->>'id', '') <> ''
         and e->>'kind' in ('full', 'practical', 'regulation')
         and e->>'score' ~ '^[0-9]{1,4}$' and e->>'max' ~ '^[0-9]{1,4}$'
         and e->>'correct' ~ '^[0-9]{1,4}$' and e->>'total' ~ '^[0-9]{1,4}$'
         and e->>'passed' in ('true', 'false')
         and e->>'t' ~ '^[0-9]{10,14}$'
    ), ins as (
      insert into public.exam_records (student_id, client_id, kind, label, score, max_score, correct, total, passed, subjects, taken_at)
      select v.student_id, cid, kind, label, score, mx, correct, total, passed, subjects,
             case when t between lo and hi then t else now() end
        from ok
      on conflict (student_id, client_id) do nothing
      returning 1
    )
    select count(*) into n_exam from ins;
  end if;

  update public.student_sessions set last_seen_at = now() where id = p_token;
  update public.students set last_seen_at = now() where id = v.student_id;
  insert into public.daily_activity (student_id, day, visits)
  values (v.student_id, public.prop_today(), 0)
  on conflict (student_id, day) do nothing;

  return json_build_object('result', 'ok', 'answers', n_ans, 'exams', n_exam);
end;
$$;

-- GitHub Actions 每天呼叫，避免免費方案 7 天沒活動被暫停
create or replace function public.keepalive()
returns integer language sql stable set search_path = public as $$
  select 1;
$$;

-- ---------- 後台統計函數（只有管理員能用） ----------
create or replace function public.admin_overview(p_days integer default 30)
returns json language plpgsql stable security invoker set search_path = public as $$
declare
  d0 date := public.prop_today() - (greatest(least(p_days, 365), 7) - 1);
  r json;
begin
  if not public.is_exam_admin() then raise exception 'not authorized'; end if;
  select json_build_object(
    'today', public.prop_today(),
    'totals', (select json_build_object(
        'students',        (select count(*) from students),
        'disabled',        (select count(*) from students where not is_active),
        'new_7d',          (select count(*) from students where created_at >= now() - interval '7 days'),
        'active_today',    (select count(*) from daily_activity where day = public.prop_today()),
        'active_7d',       (select count(distinct student_id) from daily_activity where day > public.prop_today() - 7),
        'active_30d',      (select count(distinct student_id) from daily_activity where day > public.prop_today() - 30),
        'visits',          (select coalesce(sum(visits), 0) from daily_activity),
        'answers',         (select count(*) from answer_logs),
        'correct',         (select count(*) from answer_logs where is_correct),
        'exams',           (select count(*) from exam_records),
        'exams_passed',    (select count(*) from exam_records where passed))),
    'daily', (select coalesce(json_agg(x order by x.day), '[]') from (
        select g.day::date as day,
               (select count(*) from daily_activity a where a.day = g.day and a.visits > 0) as active,
               (select coalesce(sum(visits), 0) from daily_activity a where a.day = g.day) as visits,
               (select count(*) from answer_logs l
                 where (l.answered_at at time zone 'Asia/Taipei')::date = g.day) as answers,
               (select count(*) from exam_records e
                 where (e.taken_at at time zone 'Asia/Taipei')::date = g.day) as exams
          from generate_series(d0, public.prop_today(), interval '1 day') g(day)) x),
    'by_category', (select coalesce(json_agg(x order by x.answers desc), '[]') from (
        select category, count(*) as answers, count(*) filter (where is_correct) as correct,
               count(distinct student_id) as students
          from answer_logs group by category) x),
    'by_mode', (select coalesce(json_agg(x order by x.answers desc), '[]') from (
        select mode, count(*) as answers from answer_logs group by mode) x),
    'by_unit', (select coalesce(json_agg(x order by x.students desc, x.unit_name), '[]') from (
        select s.unit_name,
               count(*) as students,
               count(*) filter (where s.last_seen_at >= now() - interval '30 days') as active_30d,
               coalesce(sum(a.answers), 0) as answers,
               coalesce(sum(a.correct), 0) as correct,
               coalesce(sum(e.exams), 0) as exams,
               coalesce(sum(e.passed), 0) as exams_passed
          from students s
          left join (select student_id, count(*) as answers, count(*) filter (where is_correct) as correct
                       from answer_logs group by student_id) a on a.student_id = s.id
          left join (select student_id, count(*) as exams, count(*) filter (where passed) as passed
                       from exam_records group by student_id) e on e.student_id = s.id
         group by s.unit_name) x),
    'exams_by_kind', (select coalesce(json_agg(x), '[]') from (
        select kind, count(*) as n, count(*) filter (where passed) as passed,
               round(avg(score)::numeric, 1) as avg_score, max(max_score) as max_score
          from exam_records group by kind) x),
    'hard_questions', (select coalesce(json_agg(x), '[]') from (
        select question_id, min(category) as category, count(*) as attempts,
               count(*) filter (where not is_correct) as wrong
          from answer_logs group by question_id
        having count(*) >= 5 and count(*) filter (where not is_correct) > 0
         order by count(*) filter (where not is_correct)::numeric / count(*) desc, count(*) desc
         limit 20) x)
  ) into r;
  return r;
end;
$$;

create or replace function public.admin_students()
returns table (
  id uuid, name text, unit_name text, employee_id text, is_active boolean, notes text,
  created_at timestamptz, last_seen_at timestamptz, login_count integer,
  devices bigint, active_days bigint, visits bigint,
  answers bigint, correct bigint, exams bigint, exams_passed bigint, best_full_score integer)
language plpgsql stable security invoker set search_path = public as $$
#variable_conflict use_column
begin
  if not public.is_exam_admin() then raise exception 'not authorized'; end if;
  return query
  select s.id, s.name, s.unit_name, s.employee_id, s.is_active, s.notes,
         s.created_at, s.last_seen_at, s.login_count,
         coalesce(ss.n, 0), coalesce(da.days, 0), coalesce(da.visits, 0),
         coalesce(a.n, 0), coalesce(a.c, 0), coalesce(e.n, 0), coalesce(e.p, 0), e.best
    from students s
    left join (select student_id, count(*) n from student_sessions group by 1) ss on ss.student_id = s.id
    left join (select student_id, count(*) filter (where visits > 0) days, sum(visits) visits
                 from daily_activity group by 1) da on da.student_id = s.id
    left join (select student_id, count(*) n, count(*) filter (where is_correct) c
                 from answer_logs group by 1) a on a.student_id = s.id
    left join (select student_id, count(*) n, count(*) filter (where passed) p,
                      max(score) filter (where kind = 'full')::int best
                 from exam_records group by 1) e on e.student_id = s.id
   order by s.last_seen_at desc nulls last;
end;
$$;

create or replace function public.admin_student_detail(p_student uuid)
returns json language plpgsql stable security invoker set search_path = public as $$
begin
  if not public.is_exam_admin() then raise exception 'not authorized'; end if;
  return json_build_object(
    'by_category', (select coalesce(json_agg(x order by x.answers desc), '[]') from (
        select category, count(*) as answers, count(*) filter (where is_correct) as correct
          from answer_logs where student_id = p_student group by category) x),
    'exams', (select coalesce(json_agg(x order by x.taken_at desc), '[]') from (
        select kind, label, score, max_score, correct, total, passed, taken_at
          from exam_records where student_id = p_student order by taken_at desc limit 30) x),
    'days', (select coalesce(json_agg(x order by x.day desc), '[]') from (
        select a.day, a.visits,
               (select count(*) from answer_logs l where l.student_id = p_student
                  and (l.answered_at at time zone 'Asia/Taipei')::date = a.day) as answers
          from daily_activity a where a.student_id = p_student order by a.day desc limit 60) x));
end;
$$;

-- ---------- 權限 ----------
do $$
declare t text; p record;
begin
  foreach t in array array['students', 'student_sessions', 'answer_logs', 'exam_records', 'daily_activity'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, public', t);
    execute format('revoke truncate, references, trigger on public.%I from authenticated', t);
    for p in select policyname from pg_policies where schemaname = 'public' and tablename = t loop
      execute format('drop policy %I on public.%I', p.policyname, t);
    end loop;
    execute format('create policy admin_all on public.%I for all to authenticated
                      using (public.is_exam_admin()) with check (public.is_exam_admin())', t);
  end loop;
end $$;
grant select, update, delete on public.students, public.student_sessions, public.answer_logs,
  public.exam_records, public.daily_activity to authenticated;

revoke all on function public.prop_session_student(uuid) from public, anon, authenticated;
revoke all on function public.prop_login(text, text, text, text, text) from public;
revoke all on function public.prop_ping(uuid) from public;
revoke all on function public.prop_log(uuid, jsonb, jsonb) from public;
revoke all on function public.admin_overview(integer) from public, anon;
revoke all on function public.admin_students() from public, anon;
revoke all on function public.admin_student_detail(uuid) from public, anon;
grant execute on function public.prop_login(text, text, text, text, text) to anon, authenticated;
grant execute on function public.prop_ping(uuid) to anon, authenticated;
grant execute on function public.prop_log(uuid, jsonb, jsonb) to anon, authenticated;
grant execute on function public.keepalive() to anon, authenticated;
grant execute on function public.admin_overview(integer) to authenticated;
grant execute on function public.admin_students() to authenticated;
grant execute on function public.admin_student_detail(uuid) to authenticated;

/* ── 回滾（全部移除，前端會自動退回「免登入、只存本機」模式之前，請先把 index.html 的
      PROP_BACKEND 設回空字串）──
drop function if exists public.admin_student_detail(uuid), public.admin_students(),
  public.admin_overview(integer), public.keepalive(), public.prop_log(uuid, jsonb, jsonb),
  public.prop_ping(uuid), public.prop_login(text, text, text, text, text),
  public.prop_session_student(uuid), public.is_exam_admin(), public.prop_clean(text), public.prop_today();
drop table if exists public.daily_activity, public.exam_records, public.answer_logs,
  public.student_sessions, public.students;
*/
