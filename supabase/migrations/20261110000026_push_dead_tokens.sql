-- 0026: мёртвые push-токены (ТЗ раздел 9: push только на живой токен, иначе SMS).
-- Провайдер ответил "токен не зарегистрирован" -> устройство удаляется. Если живых устройств не
-- осталось, уведомление уходит по SMS (когда событию SMS разрешён) или закрывается как failed.

-- push-строка помнит, разрешён ли событию SMS: notify() знает это только в момент создания
alter table public.notifications add column sms_fallback boolean not null default false;

create or replace function public.notify(p_user_id uuid, p_type text, p_payload jsonb default '{}'::jsonb, p_allow_sms boolean default true, p_scheduled_for timestamp with time zone default null::timestamp with time zone)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_at    timestamptz := coalesce(p_scheduled_for, now());
  v_local timestamp   := v_at at time zone 'Africa/Luanda';
  v_deliver_at timestamptz := p_scheduled_for;
  v_urgent boolean := p_type like 'payment\_%' or p_type like 'booking\_%' or p_type like 'dispute\_%'
                   or p_type in ('trip_cancelled', 'refund_done', 'pin_ready', 'trip_reminder_2h', 'reconciliation_alert', 'driver_arrived');
  v_payload jsonb := public.notification_context(p_user_id, p_payload);
begin
  if not v_urgent and (v_local::time >= '22:00' or v_local::time < '07:00') then
    v_deliver_at := (date_trunc('day', v_local) + case when v_local::time >= '22:00' then interval '1 day' else interval '0' end
                     + interval '7 hours') at time zone 'Africa/Luanda';
  end if;

  insert into public.notifications (user_id, type, channel, payload, scheduled_for, status, sent_at)
  values (p_user_id, p_type, 'inapp', v_payload, p_scheduled_for, 'sent', now());
  if exists (select 1 from public.devices where user_id = p_user_id) then
    insert into public.notifications (user_id, type, channel, payload, scheduled_for, sms_fallback)
    values (p_user_id, p_type, 'push', v_payload, v_deliver_at, p_allow_sms);
  elsif p_allow_sms then
    insert into public.notifications (user_id, type, channel, payload, scheduled_for)
    values (p_user_id, p_type, 'sms', v_payload, v_deliver_at);
  end if;
end $$;

-- notify (Edge) сообщает токены, которые провайдер назвал мёртвыми; пустой список - устройств уже нет.
-- Ответ: 'kept' - живые устройства есть, строка не тронута; 'sms' - строка переведена на SMS, слать
-- сейчас; 'failed' - слать некуда, строка закрыта.
create or replace function public.push_tokens_dead(id uuid, tokens text[])
returns text language plpgsql security definer set search_path = public as $$
declare
  v_id   uuid := id;
  v_note public.notifications;
begin
  select * into v_note from public.notifications where notifications.id = v_id for update;
  if v_note.id is null then return 'failed'; end if;

  delete from public.devices where user_id = v_note.user_id and push_token = any(coalesce(tokens, '{}'));

  if v_note.status <> 'queued' or v_note.channel <> 'push'
     or exists (select 1 from public.devices where user_id = v_note.user_id) then
    return 'kept';
  end if;

  if v_note.sms_fallback then
    -- счётчик попыток начинается заново: у SMS свои три попытки
    update public.notifications set channel = 'sms', error = null, payload = payload - 'attempts'
    where notifications.id = v_note.id;
    return 'sms';
  end if;

  update public.notifications set status = 'failed', error = 'no live devices' where notifications.id = v_note.id;
  return 'failed';
end $$;

revoke all on function public.push_tokens_dead(uuid, text[]) from public, anon, authenticated;
grant execute on function public.push_tokens_dead(uuid, text[]) to service_role;
