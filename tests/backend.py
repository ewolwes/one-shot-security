"""Kalkan testi icin kucuk sahte uygulama."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class App(BaseHTTPRequestHandler):
    def reply(self):
        self.rfile.read(int(self.headers.get("Content-Length") or 0))
        self.send_response(200)
        self.send_header("Set-Cookie", "sid=abc; Path=/")
        self.send_header("Set-Cookie", "XSRF-TOKEN=def; Path=/")
        self.send_header("Content-Length", "2")
        self.end_headers()
        self.wfile.write(b"ok")

    do_GET = do_POST = do_PUT = do_DELETE = reply

    def log_message(self, *args):
        pass


ThreadingHTTPServer(("0.0.0.0", 9000), App).serve_forever()
