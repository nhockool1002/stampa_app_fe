// Ký App Sign thay cho bản web: secret chỉ nằm trong biến môi trường của Vercel, không bao giờ xuống trình duyệt.
// Trình duyệt gọi /api/proxy?p=<đường dẫn API>&q=<query đã sắp xếp>.
import { createHash, createHmac, randomBytes } from 'node:crypto';

const DEFAULT_BASE = 'https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp';
const FORWARD = ['authorization', 'x-platform', 'x-app-version', 'x-device-id', 'accept-language'];

const fail = (status, code, message) => Response.json({ success: false, code, message }, { status, headers: { 'Cache-Control': 'no-store' } });

export function sign({ secret, method, path, query, timestamp, nonce, body }) {
  const canonical = [method, path, query, timestamp, nonce, createHash('sha256').update(body).digest('hex')].join('\n');
  return createHmac('sha256', secret).update(canonical).digest('hex');
}

async function handle(request) {
  const site = request.headers.get('sec-fetch-site');
  if (site && site !== 'same-origin') return fail(403, 'PREVIEW_FORBIDDEN', 'Chỉ trang xem thử được gọi API này.');
  const { STAMPA_APP_ID: id, STAMPA_APP_SECRET: secret, STAMPA_API_BASE } = process.env;
  if (!id || !secret) return fail(503, 'PREVIEW_CONFIG_MISSING', 'Chưa khai báo STAMPA_APP_ID / STAMPA_APP_SECRET trên Vercel.');

  const params = new URL(request.url).searchParams;
  const p = params.get('p') ?? '';
  const query = params.get('q') ?? '';
  if (!/^(\/[A-Za-z0-9_~-][A-Za-z0-9_.~-]*)+$/.test(p) || /[\s#]/.test(query)) return fail(400, 'PREVIEW_BAD_PATH', 'Đường dẫn API không hợp lệ.');

  const url = new URL((STAMPA_API_BASE || DEFAULT_BASE).replace(/\/$/, '') + p);
  const method = request.method;
  const body = method === 'GET' ? '' : await request.text();
  const timestamp = String(Math.floor(Date.now() / 1000));
  const nonce = randomBytes(16).toString('hex');
  const headers = {
    'Content-Type': 'application/json',
    Accept: 'application/json',
    'X-App-ID': id,
    'X-Timestamp': timestamp,
    'X-Nonce': nonce,
    'X-Signature': sign({ secret, method, path: url.pathname, query, timestamp, nonce, body }),
  };
  for (const h of FORWARD) if (request.headers.get(h)) headers[h] = request.headers.get(h);

  try {
    const res = await fetch(url.origin + url.pathname + (query && `?${query}`), { method, headers, body: method === 'GET' ? undefined : body, redirect: 'manual', signal: AbortSignal.timeout(25000) });
    return new Response(await res.arrayBuffer(), { status: res.status, headers: { 'Content-Type': res.headers.get('content-type') ?? 'application/json', 'Cache-Control': 'no-store' } });
  } catch {
    return fail(502, 'PREVIEW_UPSTREAM', 'Không kết nối được máy chủ Stampa.');
  }
}

export { handle as GET, handle as POST, handle as PATCH, handle as DELETE };
