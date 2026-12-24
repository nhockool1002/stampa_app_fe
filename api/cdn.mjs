// Tải hộ con dấu SVG và ảnh từ R2 (kho chưa bật CORS nên trình duyệt không tải trực tiếp được).
// Chỉ nhận đúng kho của Stampa: tên miền công khai và URL presigned, đều phải nằm dưới /stampaapp/.
const PUBLIC_HOST = process.env.STAMPA_CDN_HOST || 'pub-29b576bb666547c2ae498ba908dad916.r2.dev';
const MAX = 4 * 1024 * 1024; // Vercel giới hạn phản hồi 4,5 MB

export async function GET(request) {
  let url;
  try {
    url = new URL(new URL(request.url).searchParams.get('u') ?? '');
  } catch {
    return new Response('URL không hợp lệ', { status: 400 });
  }
  const allowed = url.protocol === 'https:' && !url.port && url.pathname.includes('/stampaapp/') && (url.hostname === PUBLIC_HOST || url.hostname.endsWith('.r2.cloudflarestorage.com'));
  if (!allowed) return new Response('Nguồn không được phép', { status: 403 });
  try {
    const res = await fetch(url, { redirect: 'error', signal: AbortSignal.timeout(20000) });
    const type = res.headers.get('content-type') ?? '';
    if (!res.ok) return new Response('Kho ảnh từ chối', { status: res.status });
    if (!type.startsWith('image/') || Number(res.headers.get('content-length')) > MAX) return new Response('Không phải ảnh hợp lệ', { status: 415 });
    return new Response(await res.arrayBuffer(), {
      headers: {
        'Content-Type': type,
        'Cache-Control': url.hostname === PUBLIC_HOST ? 'public, max-age=86400' : 'private, max-age=3000',
        'Content-Security-Policy': "default-src 'none'; style-src 'unsafe-inline'; sandbox", // SVG mở trực tiếp cũng không chạy được script
        'X-Content-Type-Options': 'nosniff',
      },
    });
  } catch {
    return new Response('Không tải được ảnh', { status: 502 });
  }
}
