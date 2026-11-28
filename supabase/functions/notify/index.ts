// notify: доставка push (FCM) и SMS (castbrick) из notifications. Вызывается триггером на insert
// ({id}) и раз в минуту sweep'ом (?sweep=1) для отложенных и повторов. Результат пишет RPC
// notification_delivered, мёртвые push-токены уходят в RPC push_tokens_dead (ТЗ разделы 6, 9).
import { handler, HttpError, json, readJson } from "../_shared/http.ts";
import { isServiceCall, rpc, type Service, serviceClient } from "../_shared/supabase.ts";
import { DeadTokenError, notificationSmsProvider, pushProvider } from "../_shared/providers.ts";
import { textFor } from "../_shared/texts.ts";

interface Row {
  id: string;
  user_id: string;
  type: string;
  channel: "push" | "sms" | "inapp";
  payload: Record<string, unknown>;
}

const sms = notificationSmsProvider();
const push = pushProvider();

async function sendSms(sb: Service, note: Row, text: string): Promise<void> {
  const { data: profile } = await sb.from("profiles").select("phone").eq("id", note.user_id).single();
  if (!profile?.phone) {
    throw new Error("no phone");
  }
  await sms.send(profile.phone, text);
}

// "closed": слать некуда, строку уже закрыла база и отчёт о доставке не нужен
async function deliver(sb: Service, note: Row): Promise<"sent" | "closed"> {
  const { title, body } = textFor(note.type, note.payload);
  const smsText = `${title}: ${body}`;
  if (note.channel === "sms") {
    await sendSms(sb, note, smsText);
    return "sent";
  }
  const { data: devices } = await sb.from("devices").select("push_token").eq("user_id", note.user_id);
  const data: Record<string, string> = { type: note.type };
  for (const key of ["booking_id", "trip_id", "conversation_id", "payment_id"]) {
    if (note.payload[key]) {
      data[key] = String(note.payload[key]);
    }
  }
  let sent = 0;
  const deadTokens: string[] = [];
  const errors: string[] = [];
  for (const device of devices ?? []) {
    try {
      await push.send(device.push_token, title, body, data);
      sent++;
    } catch (error) {
      if (error instanceof DeadTokenError) {
        deadTokens.push(device.push_token);
      } else {
        errors.push(error instanceof Error ? error.message : String(error));
      }
    }
  }
  // мёртвые токены убирает база; она же решает, уходит ли уведомление по SMS (ТЗ раздел 9)
  const outcome = deadTokens.length || !devices?.length
    ? await rpc<string>(sb, "push_tokens_dead", { id: note.id, tokens: deadTokens })
    : "kept";
  if (sent) {
    return "sent";
  }
  if (outcome === "sms") {
    await sendSms(sb, note, smsText);
    return "sent";
  }
  if (outcome === "failed") {
    return "closed";
  }
  throw new Error(errors.join("; ") || "push failed");
}

Deno.serve(handler(async (req) => {
  if (!isServiceCall(req)) throw new HttpError(403, "NOT_ADMIN");
  const sb = serviceClient();
  const url = new URL(req.url);

  let q = sb
    .from("notifications")
    .select("id, user_id, type, channel, payload")
    .eq("status", "queued")
    .in("channel", ["push", "sms"])
    .or(`scheduled_for.is.null,scheduled_for.lte.${new Date().toISOString()}`)
    .order("created_at")
    .limit(100);
  if (!url.searchParams.get("sweep")) {
    const body = await readJson<{ id?: string }>(req);
    if (!body.id) throw new HttpError(400, "ID_REQUIRED");
    q = q.eq("id", body.id);
  }
  const { data: rows, error } = await q;
  if (error) throw new Error(error.message);

  let sent = 0, failed = 0;
  for (const note of (rows ?? []) as Row[]) {
    try {
      if (await deliver(sb, note) === "closed") {
        failed++;
        continue;
      }
      await rpc(sb, "notification_delivered", { id: note.id, ok: true, error: null });
      sent++;
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error);
      await rpc(sb, "notification_delivered", { id: note.id, ok: false, error: message });
      failed++;
    }
  }
  return json({ processed: rows?.length ?? 0, sent, failed });
}));
