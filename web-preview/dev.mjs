// Chạy thử trên máy giống Vercel:  node web-preview/dev.mjs   (sau khi chạy build.sh)
// Đọc App ID / secret từ app/env/dev.json nếu có.
import { createServer } from 'node:http';
import { existsSync, readFileSync, statSync } from 'node:fs';
import { extname, join, normalize } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('.', import.meta.url));
const env = join(root, '../app/env/dev.json');
if (existsSync(env)) for (const [k, v] of Object.entries(JSON.parse(readFileSync(env, 'utf8')))) process.env[k] ??= String(v);
const fns = { '/api/proxy': await import('../api/proxy.mjs'), '/api/cdn': await import('../api/cdn.mjs') };
const types = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.svg': 'image/svg+xml', '.png': 'image/png', '.ttf': 'font/ttf', '.css': 'text/css' };
const port = Number(process.env.PORT) || 5196;

createServer(async (req, res) => {
  const url = new URL(req.url, `http://localhost:${port}`);
  const fn = fns[url.pathname];
  if (fn) {
    if (!fn[req.method]) return res.writeHead(405).end();
    const chunks = [];
    for await (const c of req) chunks.push(c);
    const out = await fn[req.method](new Request(url, { method: req.method, headers: req.headers, body: ['GET', 'HEAD'].includes(req.method) ? undefined : Buffer.concat(chunks) }));
    res.writeHead(out.status, Object.fromEntries(out.headers));
    return res.end(Buffer.from(await out.arrayBuffer()));
  }
  let file = join(root, 'dist', normalize(decodeURIComponent(url.pathname)));
  if (existsSync(file) && statSync(file).isDirectory()) file = join(file, 'index.html');
  if (!existsSync(file)) return res.writeHead(404).end('404');
  res.writeHead(200, { 'Content-Type': types[extname(file)] ?? 'application/octet-stream', 'Cache-Control': 'no-store' });
  res.end(readFileSync(file));
}).listen(port, '127.0.0.1', () => console.log(`http://localhost:${port}`));
