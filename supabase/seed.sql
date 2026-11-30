-- Boleia — seed для dev/staging. Выполняется после миграций при `supabase db reset`.
-- Координаты приблизительные (для сортировки и будущих карт), не для навигации.

-- ---------------------------------------------------------------------------
-- places
-- ---------------------------------------------------------------------------
insert into public.places (name, province, slug, kind, lat, lng, aliases) values
  -- Luanda
  ('Luanda',            'Luanda',        'luanda',             'city',     -8.8390, 13.2894, '{"Lda"}'),
  ('Viana',             'Luanda',        'viana',              'town',     -8.9043, 13.3701, '{}'),
  ('Cacuaco',           'Luanda',        'cacuaco',            'town',     -8.7767, 13.3661, '{}'),
  ('Kilamba',           'Luanda',        'kilamba',            'town',     -8.9977, 13.2706, '{"Centralidade do Kilamba"}'),
  ('Catete',            'Luanda',        'catete',             'town',     -9.1000, 13.6833, '{}'),
  ('Terminal Macon (Gamek)', 'Luanda',   'terminal-macon-gamek','landmark',-8.8890, 13.2220, '{"Gamek","Macon"}'),
  ('Aeroporto 4 de Fevereiro', 'Luanda', 'aeroporto-luanda',   'landmark', -8.8584, 13.2312, '{"LAD"}'),
  -- Bengo
  ('Caxito',            'Bengo',         'caxito',             'city',     -8.5783, 13.6642, '{}'),
  -- Cuanza Norte
  ('N''dalatando',      'Cuanza Norte',  'ndalatando',         'city',     -9.2967, 14.9117, '{"Ndalatando"}'),
  ('Dondo',             'Cuanza Norte',  'dondo',              'town',     -9.6850, 14.4300, '{}'),
  -- Cuanza Sul
  ('Sumbe',             'Cuanza Sul',    'sumbe',              'city',    -11.2061, 13.8436, '{}'),
  ('Porto Amboim',      'Cuanza Sul',    'porto-amboim',       'town',    -10.7300, 13.7500, '{}'),
  ('Gabela',            'Cuanza Sul',    'gabela',             'town',    -10.8500, 14.3833, '{}'),
  ('Waku Kungo',        'Cuanza Sul',    'waku-kungo',         'town',    -11.3500, 15.1167, '{"Uaco Cungo","Cela"}'),
  -- Benguela
  ('Benguela',          'Benguela',      'benguela',           'city',    -12.5763, 13.4055, '{}'),
  ('Lobito',            'Benguela',      'lobito',             'city',    -12.3644, 13.5361, '{}'),
  ('Catumbela',         'Benguela',      'catumbela',          'town',    -12.4300, 13.5470, '{}'),
  ('Aeroporto da Catumbela', 'Benguela', 'aeroporto-catumbela','landmark',-12.4792, 13.4869, '{"CBT"}'),
  ('Terminal Rodoviário de Benguela', 'Benguela', 'terminal-benguela', 'landmark', -12.5800, 13.4100, '{}'),
  -- Huambo
  ('Huambo',            'Huambo',        'huambo',             'city',    -12.7761, 15.7392, '{}'),
  ('Caála',             'Huambo',        'caala',              'town',    -12.8525, 15.5606, '{}'),
  -- Bié
  ('Cuito',             'Bié',           'cuito',              'city',    -12.3833, 16.9333, '{"Kuito"}'),
  -- Huíla
  ('Lubango',           'Huíla',         'lubango',            'city',    -14.9167, 13.4925, '{}'),
  ('Chibia',            'Huíla',         'chibia',             'town',    -15.1833, 13.6833, '{}'),
  -- Namibe
  ('Moçâmedes',         'Namibe',        'mocamedes',          'city',    -15.1961, 12.1522, '{"Namibe"}'),
  -- Cunene
  ('Ondjiva',           'Cunene',        'ondjiva',            'city',    -17.0667, 15.7333, '{}'),
  -- Malanje
  ('Malanje',           'Malanje',       'malanje',            'city',     -9.5402, 16.3410, '{"Malange"}'),
  -- Uíge
  ('Uíge',              'Uíge',          'uige',               'city',     -7.6087, 15.0613, '{}'),
  -- Zaire
  ('Soyo',              'Zaire',         'soyo',               'city',     -6.1349, 12.3689, '{}'),
  ('M''banza Kongo',    'Zaire',         'mbanza-kongo',       'city',     -6.2667, 14.2500, '{"Mbanza Congo"}'),
  -- Cabinda
  ('Cabinda',           'Cabinda',       'cabinda',            'city',     -5.5500, 12.2000, '{}'),
  -- Lunda Norte / Lunda Sul / Moxico / Cuando Cubango
  ('Dundo',             'Lunda Norte',   'dundo',              'city',     -7.3833, 20.8333, '{}'),
  ('Saurimo',           'Lunda Sul',     'saurimo',            'city',     -9.6608, 20.3917, '{}'),
  ('Luena',             'Moxico',        'luena',              'city',    -11.7833, 19.9167, '{}'),
  ('Menongue',          'Cuando Cubango','menongue',           'city',    -14.6585, 17.6910, '{}');

-- Точки посадки (0027), координаты из OpenStreetMap. province - ключ привязки к городу у клиентов,
-- поэтому новый аэропорт Луанды записан в провинцию Luanda, хотя стоит в Icolo e Bengo.
insert into public.places (name, province, slug, kind, lat, lng, aliases) values
  -- Luanda
  ('Aeroporto Internacional Dr. António Agostinho Neto', 'Luanda', 'aeroporto-agostinho-neto', 'landmark', -9.05187, 13.49728, '{"AIAAN","NBJ","Novo Aeroporto","Aeroporto do Bom Jesus"}'),
  ('Terminal de Desembarque da Macon (Rocha Pinto)', 'Luanda', 'terminal-macon-rocha-pinto', 'landmark', -8.86968, 13.21183, '{"Macon Rocha Pinto","Desembarque Macon"}'),
  ('Estação do Bungo', 'Luanda', 'estacao-bungo', 'landmark', -8.80527, 13.24435, '{"Bungo","CFL","Estação Central de Luanda"}'),
  ('Estação de Viana', 'Luanda', 'estacao-viana', 'landmark', -8.90535, 13.37506, '{"CFL Viana"}'),
  ('Terminal Marítimo de Passageiros de Luanda', 'Luanda', 'terminal-maritimo-luanda', 'landmark', -8.80102, 13.24264, '{"Catamarã","Secil Marítima"}'),
  ('Largo da Independência', 'Luanda', 'largo-da-independencia', 'landmark', -8.82714, 13.24394, '{"Largo 1º de Maio","Primeiro de Maio"}'),
  ('Largo da Mutamba', 'Luanda', 'mutamba', 'landmark', -8.81482, 13.23158, '{"Mutamba"}'),
  ('Mercado do 30', 'Luanda', 'mercado-do-30', 'landmark', -8.95735, 13.48001, '{"Km 30","Mercado do Km 30","Mercado do Trinta"}'),
  ('Mercado do Kikolo', 'Luanda', 'mercado-do-kikolo', 'landmark', -8.79456, 13.33341, '{"Kikolo"}'),
  ('Mercado dos Kwanzas', 'Luanda', 'mercado-dos-kwanzas', 'landmark', -8.79718, 13.29772, '{"Kwanzas","Praça dos Kwanzas"}'),
  ('Rotunda do Camama', 'Luanda', 'rotunda-do-camama', 'landmark', -8.90194, 13.26119, '{"Camama"}'),
  ('Benfica (Antigo Controlo)', 'Luanda', 'benfica-luanda', 'landmark', -8.94433, 13.16399, '{"Benfica","Controlo do Benfica"}'),
  -- Benguela
  ('Estação Central do CFB (Benguela)', 'Benguela', 'estacao-cfb-benguela', 'landmark', -12.57734, 13.41186, '{"CFB Benguela","Estação de Benguela"}'),
  ('Macon Benguela (Benfica)', 'Benguela', 'macon-benguela', 'landmark', -12.58632, 13.41032, '{"Macon","Bairro Benfica"}'),
  ('Praia Morena', 'Benguela', 'praia-morena', 'landmark', -12.57817, 13.39529, '{"Marginal de Benguela"}'),
  ('Estação do Lobito (CFB)', 'Benguela', 'estacao-cfb-lobito', 'landmark', -12.34845, 13.54205, '{"CFB Lobito","Lobito Central"}'),
  ('Macon Lobito (Bela Vista)', 'Benguela', 'macon-lobito', 'landmark', -12.37906, 13.57498, '{"Macon","Bela Vista","TGL"}'),
  ('Restinga do Lobito', 'Benguela', 'restinga-lobito', 'landmark', -12.31731, 13.58127, '{"Restinga"}'),
  -- Huambo
  ('Aeroporto Albano Machado', 'Huambo', 'aeroporto-huambo', 'landmark', -12.80266, 15.74983, '{"NOV","Aeroporto do Huambo"}'),
  ('Estação CFB Huambo', 'Huambo', 'estacao-cfb-huambo', 'landmark', -12.76409, 15.74579, '{"CFB Huambo","Estação do Huambo"}'),
  ('Terminal da Macon (Huambo)', 'Huambo', 'macon-huambo', 'landmark', -12.76468, 15.72241, '{"Macon","São Pedro"}'),
  ('Mercado da Alemanha', 'Huambo', 'mercado-da-alemanha', 'landmark', -12.75929, 15.69504, '{"Alemanha"}'),
  -- Huíla
  ('Aeroporto Internacional da Mukanka', 'Huíla', 'aeroporto-lubango', 'landmark', -14.92872, 13.57079, '{"SDD","Mukanka","Aeroporto do Lubango"}'),
  ('Estação Central do Lubango (CFM)', 'Huíla', 'estacao-cfm-lubango', 'landmark', -14.92975, 13.50875, '{"CFM Lubango"}'),
  ('Macon Lubango (Nambambi)', 'Huíla', 'macon-nambambi', 'landmark', -14.88218, 13.53070, '{"Macon","Nambambi","Nambambe"}'),
  ('Tchioco (terminais)', 'Huíla', 'tchioco', 'landmark', -14.92510, 13.52833, '{"Chioco","Macon Tchioco","Huambo Expresso"}'),
  ('Terminal Rodoviário do Mutundo', 'Huíla', 'terminal-mutundo', 'landmark', -14.87424, 13.58393, '{"Mutundo","Praça do Mutundo"}'),
  -- Cuanza Sul
  ('Macon Sumbe', 'Cuanza Sul', 'macon-sumbe', 'landmark', -11.21295, 13.84648, '{"Macon"}'),
  -- Zaire
  ('Aeroporto do Soyo', 'Zaire', 'aeroporto-soyo', 'landmark', -6.14119, 12.37151, '{"SZA"}'),
  ('Terminal Fluvial de Passageiros do Soyo', 'Zaire', 'terminal-fluvial-soyo', 'landmark', -6.12797, 12.36841, '{"Porto do Soyo","Catamarã"}');

-- ---------------------------------------------------------------------------
-- route_durations — маршруты со страницами с первого дня (ТЗ раздел 15): минуты по дорожному
-- расчёту (0027), подсказка цены только у стартовых
-- ---------------------------------------------------------------------------
with r(o, d, minutes, hint) as (values
  ('luanda', 'benguela', 480, 7000),
  ('benguela', 'luanda', 480, 7000),
  ('luanda', 'lobito',   460, 7000),
  ('lobito', 'luanda',   460, 7000),
  ('luanda', 'huambo',   540, 8000),
  ('huambo', 'luanda',   540, 8000),
  ('luanda', 'sumbe',    300, 5000),
  ('sumbe',  'luanda',   300, 5000),
  ('luanda', 'lubango',  810, 10000),
  ('lubango','luanda',   810, 10000),
  ('benguela','huambo',  310, 4000),
  ('huambo', 'benguela', 310, 4000),
  ('benguela','lubango', 330, 5000),
  ('lubango','benguela', 330, 5000),
  ('luanda', 'malanje', 310, null),
  ('malanje', 'luanda', 310, null),
  ('luanda', 'uige', 280, null),
  ('uige', 'luanda', 280, null),
  ('lobito', 'huambo', 290, null),
  ('huambo', 'lobito', 290, null),
  ('lubango', 'mocamedes', 150, null),
  ('mocamedes', 'lubango', 150, null),
  ('huambo', 'cuito', 150, null),
  ('cuito', 'huambo', 150, null),
  ('luanda', 'soyo', 370, null),
  ('soyo', 'luanda', 370, null),
  ('huambo', 'lubango', 400, null),
  ('lubango', 'huambo', 400, null),
  ('luanda', 'ndalatando', 180, null),
  ('ndalatando', 'luanda', 180, null),
  ('luanda', 'porto-amboim', 250, null),
  ('porto-amboim', 'luanda', 250, null),
  ('luanda', 'caxito', 70, null),
  ('caxito', 'luanda', 70, null),
  ('benguela', 'lobito', 40, null),
  ('lobito', 'benguela', 40, null),
  ('lubango', 'ondjiva', 330, null),
  ('ondjiva', 'lubango', 330, null),
  ('luanda', 'cuito', 640, null),
  ('cuito', 'luanda', 640, null),
  ('luanda', 'mbanza-kongo', 480, null),
  ('mbanza-kongo', 'luanda', 480, null),
  ('sumbe', 'benguela', 190, null),
  ('benguela', 'sumbe', 190, null),
  ('sumbe', 'lobito', 170, null),
  ('lobito', 'sumbe', 170, null)
)
insert into public.route_durations (origin_place_id, destination_place_id, minutes, price_hint_kz)
select po.id, pd.id, r.minutes, r.hint
from r
join public.places po on po.slug = r.o
join public.places pd on pd.slug = r.d;

-- ---------------------------------------------------------------------------
-- Тестовые пользователи (auth.users → триггер создаёт profiles)
-- Телефоны совпадают с test_otp в config.toml: код 123456
-- ---------------------------------------------------------------------------
insert into auth.users (
  id, instance_id, aud, role, phone, phone_confirmed_at, encrypted_password,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change, email_change_token_current, phone_change, phone_change_token, reauthentication_token
) values
  ('11111111-1111-1111-1111-111111111111', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '244900000001', now(), '',
   '{"provider":"phone","providers":["phone"],"role":"admin"}', '{"display_name":"Admin B."}', now(), now(), '', '', '', '', '', '', '', ''),
  ('22222222-2222-2222-2222-222222222222', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '244900000002', now(), '',
   '{"provider":"phone","providers":["phone"]}', '{"display_name":"João M."}', now(), now(), '', '', '', '', '', '', '', ''),
  ('33333333-3333-3333-3333-333333333333', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '244900000003', now(), '',
   '{"provider":"phone","providers":["phone"]}', '{"display_name":"Teresa S."}', now(), now(), '', '', '', '', '', '', '', ''),
  ('44444444-4444-4444-4444-444444444444', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '244900000004', now(), '',
   '{"provider":"phone","providers":["phone"]}', '{"display_name":"Pedro K."}', now(), now(), '', '', '', '', '', '', '', ''),
  ('55555555-5555-5555-5555-555555555555', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '244900000005', now(), '',
   '{"provider":"phone","providers":["phone"]}', '{"display_name":"Ana R."}', now(), now(), '', '', '', '', '', '', '', '');

-- профили: водители João, Teresa, Pedro; пассажир Ana; админ
update public.profiles set
  avatar_url = 'https://api.dicebear.com/9.x/initials/svg?seed=' || display_name,
  birth_year = 1990,
  payout_method = case
    when id in ('22222222-2222-2222-2222-222222222222','33333333-3333-3333-3333-333333333333','44444444-4444-4444-4444-444444444444')
    then jsonb_build_object('type', 'mcx_express', 'phone', phone) end,
  is_admin = (id = '11111111-1111-1111-1111-111111111111'),
  driver_status = case
    when id = '22222222-2222-2222-2222-222222222222' then 'verified'::driver_status
    when id = '33333333-3333-3333-3333-333333333333' then 'verified'::driver_status
    else 'none'::driver_status end,
  driver_verified_at = case when id in ('22222222-2222-2222-2222-222222222222','33333333-3333-3333-3333-333333333333') then now() end,
  trips_driven = case id
    when '22222222-2222-2222-2222-222222222222' then 14
    when '33333333-3333-3333-3333-333333333333' then 6
    else 0 end,
  rating_avg = case id
    when '22222222-2222-2222-2222-222222222222' then 4.80
    when '33333333-3333-3333-3333-333333333333' then 4.50
    else 0 end,
  rating_count = case id
    when '22222222-2222-2222-2222-222222222222' then 12
    when '33333333-3333-3333-3333-333333333333' then 5
    else 0 end,
  cancels_total = case id when '44444444-4444-4444-4444-444444444444' then 1 else 0 end;

-- машины
insert into public.vehicles (id, owner_id, make, model, color, year, plate, seats_total, verified) values
  ('aaaa0000-0000-0000-0000-000000000001', '22222222-2222-2222-2222-222222222222', 'Toyota',  'Corolla', 'branco',   2018, 'LD-12-34-AB', 4, true),
  ('aaaa0000-0000-0000-0000-000000000002', '33333333-3333-3333-3333-333333333333', 'Hyundai', 'Tucson',  'cinzento', 2020, 'LD-56-78-CD', 4, true),
  ('aaaa0000-0000-0000-0000-000000000003', '44444444-4444-4444-4444-444444444444', 'Toyota',  'Hilux',   'preto',    2016, 'BG-90-12-EF', 3, false);

-- ---------------------------------------------------------------------------
-- 20 поездок на ближайшие две недели (напрямую в trips, минуя publish_trip)
-- ---------------------------------------------------------------------------
with drivers(driver_id, vehicle_id, mode) as (values
  ('22222222-2222-2222-2222-222222222222'::uuid, 'aaaa0000-0000-0000-0000-000000000001'::uuid, 'instant'::booking_mode),
  ('33333333-3333-3333-3333-333333333333'::uuid, 'aaaa0000-0000-0000-0000-000000000002'::uuid, 'approval'::booking_mode),
  ('44444444-4444-4444-4444-444444444444'::uuid, 'aaaa0000-0000-0000-0000-000000000003'::uuid, 'instant'::booking_mode)
),
routes(n, o, d, price, od, dd) as (values
  (1,  'luanda',   'benguela', 7000,  'Terminal Macon, Gamek',      'Terminal Rodoviário'),
  (2,  'benguela', 'luanda',   7000,  'Terminal Rodoviário',        'Gamek'),
  (3,  'luanda',   'lobito',   7000,  'Kilamba, entrada principal', 'Praça do Lobito'),
  (4,  'lobito',   'luanda',   7000,  'Praça do Lobito',            'Kilamba'),
  (5,  'luanda',   'huambo',   8000,  'Viana, Estalagem',           'Largo da Cidade Alta'),
  (6,  'huambo',   'luanda',   8000,  'Largo da Cidade Alta',       'Viana'),
  (7,  'luanda',   'sumbe',    5000,  'Gamek',                      'Centro'),
  (8,  'sumbe',    'luanda',   5000,  'Centro',                     'Gamek'),
  (9,  'luanda',   'lubango',  10000, 'Gamek',                      'Praça da Independência'),
  (10, 'benguela', 'huambo',   4000,  'Terminal Rodoviário',        'Largo da Cidade Alta')
),
series as (
  select r.*, g as day_offset,
         row_number() over (order by r.n, g) as rn
  from routes r cross join generate_series(1, 2) as g
)
insert into public.trips (
  driver_id, vehicle_id, origin_place_id, destination_place_id, origin_detail, destination_detail,
  departure_at, seats_offered, seats_available, price_per_seat_kz, booking_mode, luggage, max_two_in_back,
  status, published_at
)
select
  dr.driver_id, dr.vehicle_id, po.id, pd.id, s.od, s.dd,
  date_trunc('day', now()) + (s.n + s.day_offset * 3) * interval '1 day' + interval '6 hours' + (s.rn % 3) * interval '1 hour',
  3, 3, s.price, dr.mode, 'medium', (s.rn % 2 = 0),
  'published', now()
from series s
join public.places po on po.slug = s.o
join public.places pd on pd.slug = s.d
join lateral (
  select * from drivers offset (s.rn % 3) limit 1
) dr on true;

refresh materialized view public.route_stats;
