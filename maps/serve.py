"""Phục vụ maps/dist trên máy để xem thử: có Range (206) và CORS như server thật. Dùng: serve.py [cổng]"""
import http.server, os, re, sys


class H(http.server.SimpleHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'

    def end_headers(self):
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Headers', 'Range')
        self.send_header('Access-Control-Expose-Headers', 'ETag, Content-Range, Content-Length')
        super().end_headers()

    def do_OPTIONS(self): self.send_response(204); self.send_header('Content-Length', '0'); self.end_headers()

    def do_GET(self):
        m = re.match(r'bytes=(\d+)-(\d*)$', self.headers.get('Range', ''))
        p = self.translate_path(self.path)
        if not m or not os.path.isfile(p): return super().do_GET()
        size = os.path.getsize(p); a = int(m[1]); b = min(int(m[2] or size - 1), size - 1)
        self.send_response(206)
        self.send_header('Content-Range', f'bytes {a}-{b}/{size}'); self.send_header('Content-Length', str(b - a + 1)); self.end_headers()
        with open(p, 'rb') as f: f.seek(a); self.wfile.write(f.read(b - a + 1))

    def log_message(self, *a): pass


os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'dist'))
http.server.ThreadingHTTPServer(('127.0.0.1', int(sys.argv[1]) if len(sys.argv) > 1 else 5198), H).serve_forever()
