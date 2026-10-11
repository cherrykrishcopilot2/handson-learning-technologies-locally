"""Serve the first order API and a local frontend preview. This is a learning server."""
# Use Python's built-in modules. This slice requires no third-party packages.
import argparse
import json
import threading
import uuid
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

# Find frontend files relative to this source file, not the current terminal folder.
FRONTEND = Path(__file__).resolve().parent.parent / "frontend"
# Accept only these static paths. Do not expose arbitrary files or directory listings.
STATIC_FILES = {
    "/": ("index.html", "text/html; charset=utf-8"),
    "/index.html": ("index.html", "text/html; charset=utf-8"),
    "/app.js": ("app.js", "text/javascript; charset=utf-8"),
    "/styles.css": ("styles.css", "text/css; charset=utf-8"),
}
# Bound request size in bytes. An order needs only an item name and quantity.
MAX_BODY_BYTES = 4096


class OrderServer(ThreadingHTTPServer):
    """Keep records in this server process. A new process starts with an empty store."""

    # Do not keep the process alive solely for unfinished request threads.
    daemon_threads = True

    def __init__(self, address):
        # Give each server instance its own dictionary. Tests cannot share records accidentally.
        self.orders = {}
        # A lock prevents simultaneous request threads from modifying the store together.
        self.orders_lock = threading.Lock()
        # Attach the request handler and open the listening socket.
        super().__init__(address, OrderHandler)


class OrderHandler(BaseHTTPRequestHandler):
    """Translate HTTP requests into order operations and JSON responses."""

    def setup(self):
        # Prepare the request's socket and input/output streams.
        super().setup()
        # Bound idle reads. A stalled local client must not hold a thread indefinitely.
        self.connection.settimeout(10)

    def respond(self, status, body, content_type, extra_headers=None):
        # Send the HTTP status, media type and exact response byte count.
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        # Avoid showing a cached response after the API process restarts.
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        # Permit server-created headers such as the new order's Location.
        for name, value in (extra_headers or {}).items():
            self.send_header(name, value)
        self.end_headers()
        # HEAD requests return headers only. Other requests return the body bytes.
        if self.command != "HEAD":
            self.wfile.write(body)

    def json_response(self, status, payload, extra_headers=None):
        # Convert Python values to UTF-8 JSON before calculating Content-Length.
        encoded = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.respond(status, encoded, "application/json; charset=utf-8", extra_headers)

    def send_error(self, code, message=None, explain=None):
        # Keep inherited HTTP errors in the same JSON format as our API errors.
        self.json_response(code, {"error": message or self.responses.get(code, ("HTTP error",))[0]})

    def do_GET(self):
        # Separate the URL path from an optional query string.
        path = urlsplit(self.path).path
        if path == "/healthz":
            # This proves the process is responding. No external dependency is used yet.
            self.json_response(200, {"status": "ok", "storage": "memory"})
            return
        if path.startswith("/api/orders/"):
            # Read the identifier from the path. Unknown identifiers have no record.
            order_id = path.removeprefix("/api/orders/")
            with self.server.orders_lock:
                order = self.server.orders.get(order_id)
            if order is None:
                self.json_response(404, {"error": "Order not found. The API may have restarted."})
            else:
                self.json_response(200, order)
            return
        if path in STATIC_FILES:
            # Serve only the three frontend assets for the single-process local preview.
            filename, content_type = STATIC_FILES[path]
            try:
                body = (FRONTEND / filename).read_bytes()
            except FileNotFoundError:
                self.json_response(500, {"error": "Frontend asset missing. Check your source checkout."})
                return
            self.respond(200, body, content_type)
            return
        # Every other GET path is outside this first API contract.
        self.json_response(404, {"error": "Route not found."})

    def do_POST(self):
        # Accept order creation only at this exact route.
        if urlsplit(self.path).path != "/api/orders":
            self.json_response(404, {"error": "Route not found."})
            return
        # JSON is the only accepted request format for this lesson.
        if self.headers.get_content_type() != "application/json":
            self.json_response(415, {"error": "Use Content-Type: application/json."})
            return
        # Do not accept chunked requests in this small learning implementation.
        if self.headers.get("Transfer-Encoding"):
            self.json_response(400, {"error": "Send a JSON request with Content-Length."})
            return
        if self.headers.get("Content-Length") is None:
            self.json_response(411, {"error": "Content-Length is required."})
            return
        try:
            length = int(self.headers["Content-Length"])
        except ValueError:
            self.json_response(400, {"error": "Content-Length must be a positive integer."})
            return
        if length <= 0 or length > MAX_BODY_BYTES:
            # Refuse empty or oversized bodies before reading them.
            self.json_response(413, {"error": "Send between 1 and 4096 bytes of JSON."})
            return
        try:
            raw = self.rfile.read(length)
            # Reject an interrupted upload rather than storing a partial request.
            if len(raw) != length:
                raise ValueError("Incomplete request")
            payload = json.loads(raw.decode("utf-8"))
        except (ValueError, UnicodeDecodeError, RecursionError):
            self.json_response(400, {"error": "Send a valid UTF-8 JSON object."})
            return
        # Require exactly two fields. Lists, missing fields and extra fields are invalid.
        if not isinstance(payload, dict) or set(payload) != {"item", "quantity"}:
            self.json_response(400, {"error": "Provide exactly item and quantity."})
            return
        item = payload["item"]
        quantity = payload["quantity"]
        # Remove surrounding spaces. Reject empty names and names over 80 characters.
        if not isinstance(item, str) or not 1 <= len(item.strip()) <= 80:
            self.json_response(400, {"error": "Item must contain 1 to 80 characters."})
            return
        # bool is a Python integer subtype. An exact type check rejects true and false.
        if type(quantity) is not int or not 1 <= quantity <= 100:
            self.json_response(400, {"error": "Quantity must be a whole number from 1 to 100."})
            return
        # Generate the identifier on the server. The client does not choose it.
        order = {
            "order_id": str(uuid.uuid4()),
            "item": item.strip(),
            "quantity": quantity,
            # No worker exists yet. The order remains created in this slice.
            "status": "created",
            "created_at": datetime.now(timezone.utc).isoformat(),
        }
        with self.server.orders_lock:
            self.server.orders[order["order_id"]] = order
        # 201 means a new record was created. Location tells the client where to read it.
        self.json_response(201, order, {"Location": "/api/orders/" + order["order_id"]})


def main():
    # Expose only port selection. Always bind this development server to laptop loopback.
    parser = argparse.ArgumentParser(description="Local order API and frontend preview")
    parser.add_argument("--port", type=int, default=8080, help="Local HTTP port; default 8080")
    arguments = parser.parse_args()
    # The context manager closes the socket when the process exits.
    with OrderServer(("127.0.0.1", arguments.port)) as server:
        print(f"Order Processing Lab: http://127.0.0.1:{server.server_port}", flush=True)
        print("Memory storage only. Ctrl+C stops the server and discards orders.", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            # Ctrl+C is the normal way to end this local learning session.
            pass


# Importing this module in tests must not start a server automatically.
if __name__ == "__main__":
    main()
