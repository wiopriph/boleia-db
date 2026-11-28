begin;
create extension if not exists pgtap with schema extensions;
select plan(21);

-- ---------------------------------------------------------------------------
-- Миграция 0026: мёртвые push-токены удаляются, уведомление уходит по SMS или закрывается.
-- ---------------------------------------------------------------------------
create temp table ctx (name text primary key, value text);
grant all on ctx to anon, authenticated;
create function pg_temp.ctx_uuid(text) returns uuid language sql as $$ select value::uuid from ctx where name = $1 $$;
create function pg_temp.as_user(uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', $1, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);
end $$;
-- последняя строка очереди этого типа у пользователя (push или sms)
create function pg_temp.last_queued(user_name text, notification_type text) returns uuid language sql as $$
  select id from public.notifications
  where user_id = pg_temp.ctx_uuid(user_name) and type = notification_type and channel <> 'inapp'
  order by created_at desc, id desc limit 1
$$;
create function pg_temp.devices_of(user_name text) returns text language sql as $$
  select coalesce(string_agg(push_token, ',' order by push_token), '') from public.devices where user_id = pg_temp.ctx_uuid(user_name)
$$;

insert into ctx values
  ('teresa', '33333333-3333-3333-3333-333333333333'),
  ('ana',    '55555555-5555-5555-5555-555555555555');

delete from public.devices where user_id in (pg_temp.ctx_uuid('ana'), pg_temp.ctx_uuid('teresa'));
insert into public.devices (user_id, platform, push_token) values
  (pg_temp.ctx_uuid('ana'), 'android', 'tok-a'),
  (pg_temp.ctx_uuid('ana'), 'ios', 'tok-b'),
  (pg_temp.ctx_uuid('teresa'), 'android', 'tok-t');

-- 1. push-строка помнит, разрешён ли событию SMS
select public.notify(pg_temp.ctx_uuid('ana'), 'booking_accepted', '{}');
insert into ctx values ('n_money', pg_temp.last_queued('ana', 'booking_accepted')::text);
select is((select (channel::text, sms_fallback) from public.notifications where id = pg_temp.ctx_uuid('n_money')),
  ('push'::text, true), 'push row of an sms-worthy event keeps the fallback');
select public.notify(pg_temp.ctx_uuid('ana'), 'new_message', '{}', false);
insert into ctx values ('n_chat', pg_temp.last_queued('ana', 'new_message')::text);
select is((select (channel::text, sms_fallback) from public.notifications where id = pg_temp.ctx_uuid('n_chat')),
  ('push'::text, false), 'push row of a chat message has no fallback');

-- 2. один токен из двух мёртв: устройство удалено, строка остаётся push
select public.notification_delivered(pg_temp.ctx_uuid('n_money'), false, 'fcm 503');
select is(public.push_tokens_dead(pg_temp.ctx_uuid('n_money'), array['tok-a', 'tok-t']), 'kept', 'a live device remains');
select is(pg_temp.devices_of('ana'), 'tok-b', 'dead device removed');
select is(pg_temp.devices_of('teresa'), 'tok-t', 'token of another user is not touched');
select is((select (channel::text, status::text) from public.notifications where id = pg_temp.ctx_uuid('n_money')),
  ('push'::text, 'queued'::text), 'row stays a queued push');

-- 3. последний токен мёртв: событие с SMS уходит по SMS, счётчик попыток с нуля
select is(public.push_tokens_dead(pg_temp.ctx_uuid('n_money'), array['tok-b']), 'sms', 'last device dead -> sms');
select is(pg_temp.devices_of('ana'), '', 'no devices left');
select is((select (channel::text, status::text, error, payload ? 'attempts') from public.notifications where id = pg_temp.ctx_uuid('n_money')),
  ('sms'::text, 'queued'::text, null::text, false), 'row switched to sms with a clean slate');
select is(public.push_tokens_dead(pg_temp.ctx_uuid('n_money'), array['tok-b']), 'kept', 'repeat on an sms row changes nothing');

-- 4. событие без SMS закрывается сразу, без трёх пустых попыток
select is(public.push_tokens_dead(pg_temp.ctx_uuid('n_chat'), '{}'), 'failed', 'no devices and no fallback -> failed');
select is((select (channel::text, status::text, error) from public.notifications where id = pg_temp.ctx_uuid('n_chat')),
  ('push'::text, 'failed'::text, 'no live devices'::text), 'chat push closed as failed');

-- 5. устройств уже нет (вышел из аккаунта между событием и доставкой): пустой список
insert into public.devices (user_id, platform, push_token) values (pg_temp.ctx_uuid('ana'), 'android', 'tok-c');
select public.notify(pg_temp.ctx_uuid('ana'), 'refund_done', '{}');
insert into ctx values ('n_logout', pg_temp.last_queued('ana', 'refund_done')::text);
delete from public.devices where push_token = 'tok-c';
select is(public.push_tokens_dead(pg_temp.ctx_uuid('n_logout'), '{}'), 'sms', 'devices gone before delivery -> sms');
select is(public.push_tokens_dead(pg_temp.ctx_uuid('n_logout'), null), 'kept', 'null list is accepted');

-- 6. следующее событие идёт по SMS сразу
select public.notify(pg_temp.ctx_uuid('ana'), 'payment_failed', '{}');
select is((select (channel::text, sms_fallback) from public.notifications where id = pg_temp.last_queued('ana', 'payment_failed')),
  ('sms'::text, false), 'without devices the next event is an sms row');

-- 7. закрытые и чужие строки не меняются
select public.notify(pg_temp.ctx_uuid('teresa'), 'booking_accepted', '{}');
insert into ctx values ('n_sent', pg_temp.last_queued('teresa', 'booking_accepted')::text);
select public.notification_delivered(pg_temp.ctx_uuid('n_sent'), true);
select is(public.push_tokens_dead(pg_temp.ctx_uuid('n_sent'), array['tok-t']), 'kept', 'delivered row is kept');
select is(pg_temp.devices_of('teresa'), '', 'the dead token is removed even when the row is closed');
select is((select (channel::text, status::text) from public.notifications where id = pg_temp.ctx_uuid('n_sent')),
  ('push'::text, 'sent'::text), 'sent stays sent');
select is(public.push_tokens_dead('00000000-0000-0000-0000-000000000000', array['tok-x']), 'failed', 'unknown id');

-- 8. права: только service_role
select ok(has_function_privilege('service_role', 'public.push_tokens_dead(uuid, text[])', 'execute'), 'service_role can report dead tokens');
select pg_temp.as_user(pg_temp.ctx_uuid('ana'));
select throws_ok($$ select public.push_tokens_dead(pg_temp.ctx_uuid('n_money'), array['tok-t']) $$, '42501', null, 'authenticated cannot report dead tokens');

select * from finish();
rollback;
