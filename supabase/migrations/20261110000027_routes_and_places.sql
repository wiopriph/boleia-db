-- 0027 Справочники: время в пути по дорожному расчёту, новые маршруты, точки посадки.
-- План: docs/plans/0027_routes_and_places.md. ТЗ: раздел 5 (route_durations), раздел 15.
--
-- Только данные, для уже засеянной базы (облако). Всё привязано к slug и идемпотентно.
-- На пустой базе (`supabase db reset`) миграция ничего не делает: мест ещё нет,
-- то же состояние целиком приносит seed.sql.

-- ---------------------------------------------------------------------------
-- 1. Минуты четырёх пар были короче дорожного расчёта на 15-24 %
-- ---------------------------------------------------------------------------
update public.route_durations rd
set minutes = v.minutes
from (values
  ('luanda',   'benguela', 480),
  ('benguela', 'luanda',   480),
  ('luanda',   'lobito',   460),
  ('lobito',   'luanda',   460),
  ('luanda',   'lubango',  810),
  ('lubango',  'luanda',   810),
  ('benguela', 'huambo',   310),
  ('huambo',   'benguela', 310)
) as v(o, d, minutes)
join public.places po on po.slug = v.o
join public.places pd on pd.slug = v.d
where rd.origin_place_id = po.id and rd.destination_place_id = pd.id;

-- ---------------------------------------------------------------------------
-- 2. Новые пары. Подсказки цены нет: её даст медиана после 20 поездок
-- ---------------------------------------------------------------------------
insert into public.route_durations (origin_place_id, destination_place_id, minutes, price_hint_kz)
select po.id, pd.id, v.minutes, null::integer
from (values
  ('luanda',       'malanje',      310),
  ('malanje',      'luanda',       310),
  ('luanda',       'uige',         280),
  ('uige',         'luanda',       280),
  ('lobito',       'huambo',       290),
  ('huambo',       'lobito',       290),
  ('lubango',      'mocamedes',    150),
  ('mocamedes',    'lubango',      150),
  ('huambo',       'cuito',        150),
  ('cuito',        'huambo',       150),
  ('luanda',       'soyo',         370),
  ('soyo',         'luanda',       370),
  ('huambo',       'lubango',      400),
  ('lubango',      'huambo',       400),
  ('luanda',       'ndalatando',   180),
  ('ndalatando',   'luanda',       180),
  ('luanda',       'porto-amboim', 250),
  ('porto-amboim', 'luanda',       250),
  ('luanda',       'caxito',        70),
  ('caxito',       'luanda',        70),
  ('benguela',     'lobito',        40),
  ('lobito',       'benguela',      40),
  ('lubango',      'ondjiva',      330),
  ('ondjiva',      'lubango',      330),
  ('luanda',       'cuito',        640),
  ('cuito',        'luanda',       640),
  ('luanda',       'mbanza-kongo', 480),
  ('mbanza-kongo', 'luanda',       480),
  ('sumbe',        'benguela',     190),
  ('benguela',     'sumbe',        190),
  ('sumbe',        'lobito',       170),
  ('lobito',       'sumbe',        170)
) as v(o, d, minutes)
join public.places po on po.slug = v.o
join public.places pd on pd.slug = v.d
on conflict (origin_place_id, destination_place_id) do nothing;

-- ---------------------------------------------------------------------------
-- 3. Точки посадки. province - ключ, по которому клиенты привязывают точку к городу,
--    поэтому новый аэропорт Луанды (он в Icolo e Bengo) записан в провинцию Luanda
-- ---------------------------------------------------------------------------
insert into public.places (name, province, slug, kind, lat, lng, aliases)
select v.name, v.province, v.slug, 'landmark'::public.place_kind, v.lat, v.lng, v.aliases::text[]
from (values
  -- Luanda
  ('Aeroporto Internacional Dr. António Agostinho Neto', 'Luanda', 'aeroporto-agostinho-neto', -9.05187, 13.49728, '{"AIAAN","NBJ","Novo Aeroporto","Aeroporto do Bom Jesus"}'),
  ('Terminal de Desembarque da Macon (Rocha Pinto)', 'Luanda', 'terminal-macon-rocha-pinto', -8.86968, 13.21183, '{"Macon Rocha Pinto","Desembarque Macon"}'),
  ('Estação do Bungo', 'Luanda', 'estacao-bungo', -8.80527, 13.24435, '{"Bungo","CFL","Estação Central de Luanda"}'),
  ('Estação de Viana', 'Luanda', 'estacao-viana', -8.90535, 13.37506, '{"CFL Viana"}'),
  ('Terminal Marítimo de Passageiros de Luanda', 'Luanda', 'terminal-maritimo-luanda', -8.80102, 13.24264, '{"Catamarã","Secil Marítima"}'),
  ('Largo da Independência', 'Luanda', 'largo-da-independencia', -8.82714, 13.24394, '{"Largo 1º de Maio","Primeiro de Maio"}'),
  ('Largo da Mutamba', 'Luanda', 'mutamba', -8.81482, 13.23158, '{"Mutamba"}'),
  ('Mercado do 30', 'Luanda', 'mercado-do-30', -8.95735, 13.48001, '{"Km 30","Mercado do Km 30","Mercado do Trinta"}'),
  ('Mercado do Kikolo', 'Luanda', 'mercado-do-kikolo', -8.79456, 13.33341, '{"Kikolo"}'),
  ('Mercado dos Kwanzas', 'Luanda', 'mercado-dos-kwanzas', -8.79718, 13.29772, '{"Kwanzas","Praça dos Kwanzas"}'),
  ('Rotunda do Camama', 'Luanda', 'rotunda-do-camama', -8.90194, 13.26119, '{"Camama"}'),
  ('Benfica (Antigo Controlo)', 'Luanda', 'benfica-luanda', -8.94433, 13.16399, '{"Benfica","Controlo do Benfica"}'),
  -- Benguela
  ('Estação Central do CFB (Benguela)', 'Benguela', 'estacao-cfb-benguela', -12.57734, 13.41186, '{"CFB Benguela","Estação de Benguela"}'),
  ('Macon Benguela (Benfica)', 'Benguela', 'macon-benguela', -12.58632, 13.41032, '{"Macon","Bairro Benfica"}'),
  ('Praia Morena', 'Benguela', 'praia-morena', -12.57817, 13.39529, '{"Marginal de Benguela"}'),
  ('Estação do Lobito (CFB)', 'Benguela', 'estacao-cfb-lobito', -12.34845, 13.54205, '{"CFB Lobito","Lobito Central"}'),
  ('Macon Lobito (Bela Vista)', 'Benguela', 'macon-lobito', -12.37906, 13.57498, '{"Macon","Bela Vista","TGL"}'),
  ('Restinga do Lobito', 'Benguela', 'restinga-lobito', -12.31731, 13.58127, '{"Restinga"}'),
  -- Huambo
  ('Aeroporto Albano Machado', 'Huambo', 'aeroporto-huambo', -12.80266, 15.74983, '{"NOV","Aeroporto do Huambo"}'),
  ('Estação CFB Huambo', 'Huambo', 'estacao-cfb-huambo', -12.76409, 15.74579, '{"CFB Huambo","Estação do Huambo"}'),
  ('Terminal da Macon (Huambo)', 'Huambo', 'macon-huambo', -12.76468, 15.72241, '{"Macon","São Pedro"}'),
  ('Mercado da Alemanha', 'Huambo', 'mercado-da-alemanha', -12.75929, 15.69504, '{"Alemanha"}'),
  -- Huíla
  ('Aeroporto Internacional da Mukanka', 'Huíla', 'aeroporto-lubango', -14.92872, 13.57079, '{"SDD","Mukanka","Aeroporto do Lubango"}'),
  ('Estação Central do Lubango (CFM)', 'Huíla', 'estacao-cfm-lubango', -14.92975, 13.50875, '{"CFM Lubango"}'),
  ('Macon Lubango (Nambambi)', 'Huíla', 'macon-nambambi', -14.88218, 13.53070, '{"Macon","Nambambi","Nambambe"}'),
  ('Tchioco (terminais)', 'Huíla', 'tchioco', -14.92510, 13.52833, '{"Chioco","Macon Tchioco","Huambo Expresso"}'),
  ('Terminal Rodoviário do Mutundo', 'Huíla', 'terminal-mutundo', -14.87424, 13.58393, '{"Mutundo","Praça do Mutundo"}'),
  -- Cuanza Sul
  ('Macon Sumbe', 'Cuanza Sul', 'macon-sumbe', -11.21295, 13.84648, '{"Macon"}'),
  -- Zaire
  ('Aeroporto do Soyo', 'Zaire', 'aeroporto-soyo', -6.14119, 12.37151, '{"SZA"}'),
  ('Terminal Fluvial de Passageiros do Soyo', 'Zaire', 'terminal-fluvial-soyo', -6.12797, 12.36841, '{"Porto do Soyo","Catamarã"}')
) as v(name, province, slug, lat, lng, aliases)
where exists (select 1 from public.places where slug = 'luanda')
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------------
-- 4. Второе написание города: web ведёт /boleias/mbanza-congo на страницу слага
-- ---------------------------------------------------------------------------
update public.places
set aliases = aliases || '{"Mbanza Congo"}'::text[]
where slug = 'mbanza-kongo' and not ('Mbanza Congo' = any (aliases));

-- страницы новых пар видны сразу, а не через час после очередного запуска cron
refresh materialized view public.route_stats;
