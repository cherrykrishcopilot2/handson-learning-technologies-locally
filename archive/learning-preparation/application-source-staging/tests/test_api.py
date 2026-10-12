"""Exercise actual HTTP requests against a temporary local API process."""
# All test dependencies come with Python. No Docker or Kubernetes is used.
import http.client
import json
import sys
import threading
import unittest
import uuid
from pathlib import Path

# Find the backend when running this file from any terminal directory.
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "backend"))
from app import OrderServer


class ApiTests(unittest.TestCase):
    def setUp(self):
        # Port zero asks the operating system for a free local port.
        # Each test receives a separate empty in-memory store.
        self.server = OrderServer(("127.0.0.1", 0))
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()

    def tearDown(self):
        # Release the thread and socket after each test, even when an assertion fails.
        self.server.shutdown()
        self.server.server_close()
        self.thread.join(timeout=2)

    def request(self, method, path, body=None, content_type="application/json"):
        # Use the real HTTP interface. Assertions do not inspect the store dictionary.
        connection = http.client.HTTPConnection("127.0.0.1", self.server.server_port, timeout=3)
        try:
            connection.request(method, path, body=body, headers={"Content-Type": content_type})
            response = connection.getresponse()
            return response.status, dict(response.getheaders()), response.read()
        finally:
            connection.close()

    def test_create_then_lookup_preserves_record(self):
        # Include Unicode and surrounding spaces to verify UTF-8 decoding and trimming.
        status, headers, raw = self.request("POST", "/api/orders", json.dumps({"item": " Café mug ", "quantity": 2}))
        self.assertEqual(status, 201)
        created = json.loads(raw)
        self.assertEqual(uuid.UUID(created["order_id"]).version, 4)
        self.assertEqual(created["item"], "Café mug")
        self.assertEqual(created["quantity"], 2)
        self.assertEqual(created["status"], "created")
        self.assertEqual(headers["Location"], "/api/orders/" + created["order_id"])
        status, _, raw = self.request("GET", headers["Location"])
        self.assertEqual(status, 200)
        self.assertEqual(json.loads(raw), created)

    def test_invalid_inputs_are_rejected(self):
        # Check failure cases that could otherwise create incorrect order records.
        cases = [
            {"item": " ", "quantity": 1}, {"item": "x" * 81, "quantity": 1},
            {"item": "Book", "quantity": 0}, {"item": "Book", "quantity": 101},
            {"item": "Book", "quantity": True}, {"item": "Book", "quantity": 1.5},
            {"item": "Book", "quantity": "2"}, {"item": "Book"},
            {"item": "Book", "quantity": 1, "status": "processed"}, [],
        ]
        for payload in cases:
            with self.subTest(payload=payload):
                status, _, raw = self.request("POST", "/api/orders", json.dumps(payload))
                self.assertEqual(status, 400)
                self.assertIn("error", json.loads(raw))

    def test_malformed_and_oversized_bodies(self):
        # Invalid JSON, invalid encoding and large requests must fail without crashing the API.
        for body, expected in [("{broken", 400), (b"\xff", 400), ("x" * 4097, 413)]:
            with self.subTest(expected=expected, size=len(body)):
                status, _, _ = self.request("POST", "/api/orders", body)
                self.assertEqual(status, expected)
        status, _, _ = self.request("POST", "/api/orders", "item=Book", "text/plain")
        self.assertEqual(status, 415)

    def test_health_assets_and_missing_routes(self):
        # Check the preview assets and health endpoint through HTTP, not file existence alone.
        for path, expected_type in [("/", "text/html"), ("/app.js", "text/javascript"), ("/styles.css", "text/css")]:
            status, headers, raw = self.request("GET", path)
            self.assertEqual(status, 200)
            self.assertTrue(headers["Content-Type"].startswith(expected_type))
            self.assertGreater(len(raw), 0)
        status, _, raw = self.request("GET", "/healthz")
        self.assertEqual(status, 200)
        self.assertEqual(json.loads(raw)["storage"], "memory")
        for path in ["/api/orders/missing", "/../backend/app.py", "/not-a-route"]:
            status, _, _ = self.request("GET", path)
            self.assertEqual(status, 404)

    def test_new_server_does_not_recover_old_order(self):
        # Demonstrate the advertised memory-only boundary with a real server restart.
        _, _, raw = self.request("POST", "/api/orders", json.dumps({"item": "Notebook", "quantity": 1}))
        order_id = json.loads(raw)["order_id"]
        self.server.shutdown()
        self.server.server_close()
        self.thread.join(timeout=2)
        self.server = OrderServer(("127.0.0.1", 0))
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()
        status, _, _ = self.request("GET", "/api/orders/" + order_id)
        self.assertEqual(status, 404)


# Print each named result when running this file directly.
if __name__ == "__main__":
    unittest.main(verbosity=2)
