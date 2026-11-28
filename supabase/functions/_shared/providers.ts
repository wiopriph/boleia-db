// Доставка: castbrick (SMS) и FCM (push). Без ключей работает адаптер log: пишет в консоль, считает доставленным.

export interface SmsProvider {
  send(phone: string, text: string): Promise<void>;
}
export interface PushProvider {
  send(token: string, title: string, body: string, data: Record<string, string>): Promise<void>;
}

const logSms: SmsProvider = {
  send: (phone, text) => {
    console.log(`[sms:log] to=${phone} text=${JSON.stringify(text)}`);
    return Promise.resolve();
  },
};
// Токен, который провайдер назвал мёртвым навсегда: приложение удалено, токен отозван или чужой.
export class DeadTokenError extends Error {}

// dev: токен с префиксом "dead-" изображает удалённое приложение
const logPush: PushProvider = {
  send: (token, title, body, data) => {
    if (token.startsWith("dead-")) {
      return Promise.reject(new DeadTokenError("log: dead token"));
    }
    console.log(`[push:log] token=${token.slice(0, 12)}… title=${JSON.stringify(title)} body=${JSON.stringify(body)} data=${JSON.stringify(data)}`);
    return Promise.resolve();
  },
};

// castbrick (Ангола, оплата в AOA): POST /v1/sms/send, Bearer <key>, тело {recipients, content, senderId}.
// Формат взят из рабочей интеграции amoda (в проде с 2026-09-13). senderId должен быть заведён в кабинете.
// Таймаут короче 5 секунд: столько Supabase Auth ждёт ответа Send SMS Hook.
const CASTBRICK_TIMEOUT_MS = 4500;

function castbrick(apiKey: string): SmsProvider {
  const url = Deno.env.get("CASTBRICK_URL") ?? "https://api.castbrick.co/v1/sms/send";
  const sender = Deno.env.get("SMS_SENDER_ID") ?? Deno.env.get("CASTBRICK_SENDER") ?? "Boleia";
  return {
    async send(phone, text) {
      const recipient = phone.startsWith("+") ? phone : `+${phone}`;
      const res = await fetch(url, {
        method: "POST",
        signal: AbortSignal.timeout(CASTBRICK_TIMEOUT_MS),
        headers: { "content-type": "application/json", accept: "application/json", authorization: `Bearer ${apiKey}` },
        body: JSON.stringify({ recipients: [recipient], content: text, senderId: sender }),
      });
      if (!res.ok) throw new Error(`castbrick ${res.status}: ${(await res.text()).slice(0, 200)}`);
    },
  };
}

// FCM HTTP v1 с сервисным аккаунтом: JWT RS256 -> access token -> messages:send
interface ServiceAccount {
  client_email: string;
  private_key: string;
  project_id: string;
}

function b64url(data: ArrayBuffer | string): string {
  const bytes = typeof data === "string" ? new TextEncoder().encode(data) : new Uint8Array(data);
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

async function importPrivateKey(pem: string): Promise<CryptoKey> {
  const body = pem.replace(/-----[A-Z ]+-----/g, "").replace(/\s+/g, "");
  const der = Uint8Array.from(atob(body), (c) => c.charCodeAt(0));
  return crypto.subtle.importKey("pkcs8", der, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"]);
}

let cachedToken: { value: string; exp: number } | null = null;

async function fcmAccessToken(sa: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  if (cachedToken && cachedToken.exp > now + 60) return cachedToken.value;
  const header = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = b64url(JSON.stringify({
    iss: sa.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  }));
  const key = await importPrivateKey(sa.private_key);
  const sig = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(`${header}.${claims}`));
  const assertion = `${header}.${claims}.${b64url(sig)}`;
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }),
  });
  if (!res.ok) throw new Error(`oauth ${res.status}: ${(await res.text()).slice(0, 200)}`);
  const tok = (await res.json()) as { access_token: string; expires_in: number };
  cachedToken = { value: tok.access_token, exp: now + tok.expires_in };
  return tok.access_token;
}

interface FcmErrorBody {
  error?: { details?: { errorCode?: string; fieldViolations?: { field?: string }[] }[] };
}

// UNREGISTERED: приложение удалено или токен отозван; SENDER_ID_MISMATCH: токен другого проекта Firebase;
// нарушение в поле message.token: строка не токен. Ошибка в остальном payload мёртвым токеном не считается.
function isDeadToken(responseText: string): boolean {
  let parsed: FcmErrorBody;
  try {
    parsed = JSON.parse(responseText) as FcmErrorBody;
  } catch {
    return false;
  }
  return (parsed.error?.details ?? []).some((detail) =>
    detail.errorCode === "UNREGISTERED" || detail.errorCode === "SENDER_ID_MISMATCH" ||
    (detail.fieldViolations ?? []).some((violation) => violation.field === "message.token")
  );
}

function fcm(sa: ServiceAccount): PushProvider {
  return {
    async send(token, title, body, data) {
      const access = await fcmAccessToken(sa);
      const res = await fetch(`https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`, {
        method: "POST",
        headers: { "content-type": "application/json", authorization: `Bearer ${access}` },
        body: JSON.stringify({
          message: {
            token,
            notification: { title, body },
            data,
            // без sound iOS показывает push молча
            android: { notification: { sound: "default" } },
            apns: { payload: { aps: { sound: "default" } } },
          },
        }),
      });
      if (!res.ok) {
        const responseText = await res.text();
        const message = `fcm ${res.status}: ${responseText.slice(0, 200)}`;
        throw isDeadToken(responseText) ? new DeadTokenError(message) : new Error(message);
      }
    },
  };
}

// SMS_PROVIDER = castbrick | log (имена как в amoda). Без переменной: castbrick, если есть ключ.
// log выключает отправку, не трогая ключ: код уходит в лог функции.
function smsProviderName(): "castbrick" | "log" {
  const declared = (Deno.env.get("SMS_PROVIDER") ?? "").trim().toLowerCase();
  if (declared === "log") {
    return "log";
  }
  return declared === "castbrick" || Deno.env.get("CASTBRICK_API_KEY") ? "castbrick" : "log";
}

const missingKeySms: SmsProvider = {
  send: () => Promise.reject(new Error("SMS_PROVIDER=castbrick, but CASTBRICK_API_KEY is not set")),
};

export function smsProvider(): SmsProvider {
  if (smsProviderName() === "log") {
    return logSms;
  }
  const key = Deno.env.get("CASTBRICK_API_KEY");
  return key ? castbrick(key) : missingKeySms;
}

// SMS-уведомления включаются отдельно (SMS_NOTIFICATIONS=on). На общей тестовой базе они ушли бы
// на несуществующие номера seed-пользователей за наш счёт; коды входа от этого флага не зависят.
export function notificationSmsProvider(): SmsProvider {
  return Deno.env.get("SMS_NOTIFICATIONS") === "on" ? smsProvider() : logSms;
}

// true, когда SMS реально уходят и стоят денег (не адаптер log)
export function hasRealSmsProvider(): boolean {
  return smsProviderName() === "castbrick";
}

export function pushProvider(): PushProvider {
  const raw = Deno.env.get("FCM_SERVICE_ACCOUNT_JSON");
  if (!raw) return logPush;
  return fcm(JSON.parse(raw) as ServiceAccount);
}
