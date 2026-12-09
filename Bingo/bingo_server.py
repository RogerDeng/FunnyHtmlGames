#!/usr/bin/env python3
"""bingo_server.py — Serve bingo.html + 提供共用的 /api/state"""
import http.server, socketserver, json, os, threading

PORT = 8888
STATE_FILE = 'bingo_state.json'
lock = threading.Lock()

def default_state():
    return {"phase": "lobby", "players": [], "drawn": [],
            "target": 1, "lastDrawn": None}

class Handler(http.server.SimpleHTTPRequestHandler):
    def _json(self, obj, code=200):
        body = json.dumps(obj, ensure_ascii=False).encode('utf-8')
        self.send_response(code)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(body)

    def _api_state(self):
        with lock:
            if os.path.exists(STATE_FILE):
                with open(STATE_FILE, encoding='utf-8') as f:
                    data = json.load(f)
            else:
                data = default_state()
        return data

    def do_GET(self):
        if self.path.split('?')[0] == '/api/state':
            self._json(self._api_state())
        else:
            super().do_GET()

    def do_POST(self):
        if self.path.split('?')[0] == '/api/state':
            length = int(self.headers.get('Content-Length', 0))
            body = self.rfile.read(length)
            with lock:
                with open(STATE_FILE, 'w', encoding='utf-8') as f:
                    f.write(body.decode('utf-8'))
            self._json({"ok": True})
        else:
            super().do_POST()

    def log_message(self, fmt, *args):   # 減少噪音
        pass

class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True

if __name__ == '__main__':
    with Server(('192.168.101.196', PORT), Handler) as httpd:
        print(f'Bingo server: http://192.168.101.196:{PORT}/bingo.html')
        httpd.serve_forever()
