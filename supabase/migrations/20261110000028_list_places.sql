-- Миграция 0028: список мест отдаёт сервер, уже в нужном порядке.
-- План: docs/plans/0028_list_places.md. ТЗ: раздел 6 (list_places), раздел 7 (справочник мест).

-- ---------------------------------------------------------------------------
-- 1. list_places: активные места, Луанда первой, дальше по алфавиту имени.
--    security invoker: читает через RLS таблицы, как и прямой select.
-- ---------------------------------------------------------------------------
create function public.list_places()
returns setof public.places
language sql
stable
security invoker
set search_path = public
as $$
  select p.*
  from public.places p
  where p.is_active
  order by (p.slug = 'luanda') desc, p.name, p.slug
$$;

revoke all on function public.list_places() from public;
grant execute on function public.list_places() to anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 2. Сборки клиентов, которые ещё читают таблицу без order, получают строки в том порядке, в котором
--    они лежат на диске: строки переложены в порядке list_places. Это не контракт: порядок держится
--    до первой правки места, источник порядка - только функция.
-- ---------------------------------------------------------------------------
create index places_list_order_idx on public.places ((slug <> 'luanda'), name, slug);
cluster public.places using places_list_order_idx;
drop index public.places_list_order_idx;
