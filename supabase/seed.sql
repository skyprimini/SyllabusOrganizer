-- =====================================================================
-- Optional seed data for local testing.
--
-- HOW TO USE
--   1. Sign up in the app first to get an auth.users row.
--   2. Replace `:user_id` with your real user UUID
--      (find it in Supabase Studio → Authentication → Users).
--   3. Paste this whole file into the SQL editor and run it.
--
-- The script is idempotent-ish: re-running it adds duplicate rows since
-- ids are generated. Truncate the tables first if you want a clean slate.
-- =====================================================================

\set user_id 'REPLACE-WITH-YOUR-AUTH-USER-UUID'

-- profile (the trigger creates a row on signup; this just fills it in)
update public.profiles
   set full_name = 'Test Student',
       school = 'State University',
       current_semester = 'Spring 2026'
 where id = :'user_id';

-- two example classes
with c1 as (
  insert into public.classes (user_id, name, code, instructor, color, semester, meeting_days, meeting_time, location)
  values (:'user_id', 'Intro to Algorithms', 'CSCI 411', 'Dr. Patel', '#0ea5e9', 'Spring 2026', 'MWF', '10:00–10:50', 'Sci Hall 204')
  returning id
), c2 as (
  insert into public.classes (user_id, name, code, instructor, color, semester, meeting_days, meeting_time, location)
  values (:'user_id', 'American Literature', 'ENGL 220', 'Prof. Reyes', '#f97316', 'Spring 2026', 'TR', '13:00–14:15', 'Humanities 110')
  returning id
)
-- assignments
insert into public.assignments (class_id, title, description, due_date, due_time, type, weight, completed)
select id, 'Problem Set 3', 'Greedy + DP problems', current_date + 3, '23:59', 'homework', 8, false from c1
union all
select id, 'Midterm Exam',  'Covers chapters 1–6',  current_date + 9, '14:00', 'exam',     25, false from c1
union all
select id, 'Essay: The Great Gatsby', 'Theme analysis, 5 pages', current_date + 5, null, 'project',  20, false from c2
union all
select id, 'Reading Quiz', 'Hemingway short stories', current_date + 1, '10:00', 'quiz',  5,  false from c2;

-- important dates
with c1 as (select id from public.classes where user_id = :'user_id' and code = 'CSCI 411' order by created_at desc limit 1),
     c2 as (select id from public.classes where user_id = :'user_id' and code = 'ENGL 220' order by created_at desc limit 1)
insert into public.important_dates (class_id, title, date, type, notes)
select id, 'No class — Spring break', current_date + 14, 'no_class', null from c1
union all
select id, 'Final exam',              current_date + 60, 'exam',     'In Sci Hall 204' from c1
union all
select id, 'Library research workshop (optional)', current_date + 7, 'other', null from c2;
