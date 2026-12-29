import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HOST = os.getenv("HOST", "0.0.0.0")
PORT = int(os.getenv("PORT", "8080"))
VERSION = os.getenv("APP_VERSION", "0.2.0")

TITLES = [
    {"id": 1, "title": "Nightfall Dispatch", "tag": "Trending"},
    {"id": 2, "title": "Mumbai Grid", "tag": "Originals"},
]


class Handler(BaseHTTPRequestHandler):
    def _send_json(self, status_code: int, payload: dict | list) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        if self.path == "/health":
            self._send_json(
                200,
                {
                    "status": "ok",
                    "service": "pulsetrack-watchlist",
                    "version": VERSION,
                },
            )
        elif self.path == "/titles":
            self._send_json(200, {"version": VERSION, "titles": TITLES})
        else:
            self._send_json(404, {"error": "not_found", "path": self.path})

    def log_message(self, format: str, *args) -> None:
        print(f"[server] {self.address_string()} - {format % args}", flush=True)


if __name__ == "__main__":
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    print(f"PulseTrack server listening on http://{HOST}:{PORT} (v{VERSION})", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
