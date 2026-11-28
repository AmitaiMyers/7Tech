-- Checks the Google Form export layout. scripts/test_db.sh generates :import_file from fixtures/form_sample.csv.
\set ON_ERROR_STOP 1
\o /dev/null
\i :import_file

create function pg_temp.check(ok boolean, what text) returns void
language plpgsql as $$ begin if not ok then raise exception 'FAILED: %', what; end if; end $$;

select pg_temp.check((select count(*) from public.members where email like '%.form@example.com') = 2, 're-submission collapses to one member');
select pg_temp.check((select company from public.members where email = 'gil.form@example.com') = 'New Co', 'newest submission wins');
select pg_temp.check((select updated_at from public.members where email = 'tal.form@example.com') = '2023-09-26 16:41:14+00', 'US date read as month/day');
select pg_temp.check((select course from public.members where email = 'gil.form@example.com') = '62', 'curly-quoted Hebrew numeral converted');
select pg_temp.check((select course from public.members where email = 'tal.form@example.com') = 'צוללן 118', 'course with track kept as written');
\echo 'ALL FORM IMPORT TESTS PASSED'
