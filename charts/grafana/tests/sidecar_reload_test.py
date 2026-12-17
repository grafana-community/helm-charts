import base64
import importlib.util
import io
import os
import socket
import threading
import unittest
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from unittest import mock

from urllib3.connection import HTTPConnection
from urllib3.exceptions import NewConnectionError


class ReloadTest(unittest.TestCase):
    def setUp(self):
        environment = mock.patch.dict(os.environ, {"NO_PROXY": "*"}, clear=True)
        environment.start()
        self.addCleanup(environment.stop)
        self.reload = self.load_reload()

    def load_reload(self, **environment):
        source = Path(__file__).resolve().parents[1] / "files" / "sidecar-reload.py"
        specification = importlib.util.spec_from_file_location("sidecar_reload", source)
        module = importlib.util.module_from_spec(specification)
        with mock.patch.dict(os.environ, environment):
            with mock.patch("builtins.open", side_effect=PermissionError):
                specification.loader.exec_module(module)
        module.LOG = io.StringIO()
        module.BACKOFF_FACTOR = 0
        return module

    @contextmanager
    def server(self, responses=()):
        pending = iter(responses)
        received = []

        class Handler(BaseHTTPRequestHandler):
            def do_POST(self):
                received.append((self.path, self.headers.get("Authorization")))
                status = next(pending, 200)
                if status is None:
                    self.connection.shutdown(socket.SHUT_RDWR)
                    self.connection.close()
                    return
                self.send_response(status)
                if status == 302:
                    self.send_header("Location", "/redirected")
                self.end_headers()

            def do_GET(self):
                received.append((self.path, self.headers.get("Authorization")))
                self.send_response(503 if self.path == "/healthz" else 200)
                self.end_headers()
                if self.path == "/healthz":
                    self.wfile.write(b"NOT READY")

            def log_message(self, *_):
                pass

        with ThreadingHTTPServer(("127.0.0.1", 0), Handler) as server:
            thread = threading.Thread(target=server.serve_forever)
            thread.start()
            self.reload.RELOAD_URL = f"http://127.0.0.1:{server.server_port}/reload"
            self.reload.HEALTH_PORT = str(server.server_port)
            try:
                yield received
            finally:
                server.shutdown()
                thread.join()

    def test_posts_with_reload_credentials(self):
        self.reload.USERNAME = "test-user"
        self.reload.PASSWORD = "test-password"
        with self.server() as received:
            self.assertTrue(self.reload.reload())
        credentials = base64.b64encode(b"test-user:test-password").decode()
        self.assertEqual(received, [("/reload", f"Basic {credentials}")])

    def test_does_not_follow_redirects(self):
        with self.server([302]) as received:
            self.assertFalse(self.reload.reload())
        self.assertEqual(received, [("/reload", None)])

    def test_does_not_retry_authentication_failure(self):
        with self.server([401]) as received:
            self.assertFalse(self.reload.reload())
        self.assertEqual(len(received), 1)

    def test_retries_server_errors(self):
        with self.server([503, 200]) as received:
            self.assertTrue(self.reload.reload())
        self.assertEqual(len(received), 2)

    def test_connect_retry_limit(self):
        for limit in (0, 1):
            with self.subTest(limit=limit):
                self.reload = self.load_reload(REQ_RETRY_CONNECT=str(limit))
                self.reload.RELOAD_URL = "http://127.0.0.1:12345/reload"
                with mock.patch.object(
                    HTTPConnection,
                    "connect",
                    side_effect=NewConnectionError(None, "connection refused"),
                ) as connect:
                    self.assertFalse(self.reload.reload())
                self.assertEqual(connect.call_count, limit + 1)

    def test_read_retry_limit(self):
        for limit in (0, 1):
            with self.subTest(limit=limit):
                self.reload = self.load_reload(REQ_RETRY_READ=str(limit))
                with self.server([None] * 6) as received:
                    self.assertFalse(self.reload.reload())
                self.assertEqual(len(received), limit + 1)

    def test_total_retry_limit_caps_read_retries(self):
        self.reload = self.load_reload(REQ_RETRY_TOTAL="1", REQ_RETRY_READ="5")
        with self.server([None] * 6) as received:
            self.assertFalse(self.reload.reload())
        self.assertEqual(len(received), 2)

    def test_total_retry_limit_caps_connect_retries(self):
        self.reload = self.load_reload(REQ_RETRY_TOTAL="1", REQ_RETRY_CONNECT="10")
        self.reload.RELOAD_URL = "http://127.0.0.1:12345/reload"
        with mock.patch.object(
            HTTPConnection,
            "connect",
            side_effect=NewConnectionError(None, "connection refused"),
        ) as connect:
            self.assertFalse(self.reload.reload())
        self.assertEqual(connect.call_count, 2)

    def test_skips_reload_during_initial_sync(self):
        self.reload.SKIP_INIT = True
        with self.server() as received:
            self.assertEqual(self.reload.main(), 0)
        self.assertEqual(received, [("/healthz", None)])


if __name__ == "__main__":
    unittest.main()
