begin;
create extension if not exists pgtap with schema extensions;
select plan(9);

-- ---------------------------------------------------------------------------
-- Миграция 0028: list_places отдаёт активные места, Луанда первой, дальше по алфавиту.
-- ---------------------------------------------------------------------------
create function pg_temp.listed() returns table (ordinal bigint, slug text, name text) language sql as $$
  select row_number() over (), place.slug, place.name from public.list_places() as place
$$;

select has_function('public', 'list_places', array[]::text[], 'list_places существует');

select is(
  (select slug from pg_temp.listed() where ordinal = 1),
  'luanda',
  'Луанда первой'
);

select is(
  (select array_agg(name order by ordinal) from pg_temp.listed() where ordinal > 1),
  (select array_agg(name order by name, slug) from public.places where is_active and slug <> 'luanda'),
  'остальные места по алфавиту, города, посёлки и точки посадки вперемешку'
);

select is(
  (select count(*) from pg_temp.listed()),
  (select count(*) from public.places where is_active),
  'в списке все активные места'
);

-- новое место встаёт по алфавиту, а не в конец
insert into public.places (name, province, slug, kind) values ('Aaa Teste', 'Luanda', 'aaa-teste', 'town');

select is(
  (select slug from pg_temp.listed() where ordinal = 2),
  'aaa-teste',
  'новое место занимает своё место по алфавиту'
);

-- переименование не меняет правило: Луанда остаётся первой по слагу, а не по имени
update public.places set name = 'Zzz Luanda' where slug = 'luanda';

select is(
  (select slug from pg_temp.listed() where ordinal = 1),
  'luanda',
  'Луанда первая по слагу, имя на порядок не влияет'
);

update public.places set is_active = false where slug = 'aaa-teste';

select is(
  (select count(*) from pg_temp.listed() where slug = 'aaa-teste'),
  0::bigint,
  'выключенное место в список не попадает'
);

set local role anon;
select lives_ok('select count(*) from public.list_places()', 'аноним читает список');
reset role;

select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
set local role authenticated;
select lives_ok('select count(*) from public.list_places()', 'вошедший пользователь читает список');
reset role;

select * from finish();
rollback;
