import fcntl
import io
import json
import os
import runpy
import tempfile
import unittest
from pathlib import Path
from unittest import mock
from urllib.error import HTTPError
from urllib.parse import urlencode, urlsplit


SCRIPT = Path(__file__).resolve().parents[1] / "files" / "repository-sync.py"

REPOSITORIES = "/apis/provisioning.grafana.app/v0alpha1/namespaces/default/repositories"
CONNECTIONS = "/apis/provisioning.grafana.app/v0alpha1/namespaces/default/connections"
MANAGED = {"app.kubernetes.io/managed-by": "grafana-repository-sidecar"}
SELECTOR = urlencode({"labelSelector": "app.kubernetes.io/managed-by=grafana-repository-sidecar"})
LIVE_REPOSITORY = {"metadata": {"name": "external"}, "spec": {"connection": {"name": "github-app"}}}
TERMINATING = {
    "metadata": {"name": "dashboards", "deletionTimestamp": "now"},
    "spec": {"connection": {"name": "github-app"}},
}
REPOSITORY = """apiVersion: provisioning.grafana.app/v0alpha1
kind: Repository
metadata:
  name: dashboards
spec:
  title: Dashboards
"""
CONNECTION = """apiVersion: provisioning.grafana.app/v0alpha1
kind: Connection
metadata:
  name: dashboards
spec:
  type: github
"""


def open_without_proc(path, *args, **kwargs):
    if path == "/proc/1/fd/1":
        raise PermissionError(path)
    return open(path, *args, **kwargs)


def managed(name):
    return {"metadata": {"name": name, "labels": MANAGED}}


class RepositorySyncTest(unittest.TestCase):
    def setUp(self):
        folder = self.enterContext(tempfile.TemporaryDirectory())
        self.folder = Path(folder)
        self.environment = {"FOLDER": folder, "REPOSITORY_SYNC_TIMEOUT": "0"}
        self.requests = []
        self.repositories = {}
        self.connections = {}
        self.health = iter([])
        self.responses = {}
        self.enterContext(mock.patch("urllib.request.urlopen", side_effect=self.respond))
        self.launch = self.enterContext(mock.patch("subprocess.Popen"))
        self.sleep = self.enterContext(mock.patch("time.sleep"))
        self.logs = self.enterContext(mock.patch("sys.stderr", new_callable=io.StringIO))

    def respond(self, request, **kwargs):
        if isinstance(request, str):
            result = next(self.health, 200)
            if isinstance(result, Exception):
                raise result
            response = io.BytesIO()
            response.status = result
            return response

        method = request.get_method()
        url = urlsplit(request.full_url)
        path, query = url.path, url.query
        body = json.loads(request.data) if request.data else None
        self.requests.append((method, path, body))
        if self.environment.get("GRAFANA_API_USERNAME"):
            self.assertEqual(request.get_header("Authorization"), "Basic dXNlcjpwYXNz")
            self.assertIsNotNone(kwargs["context"])
        reply = self.responses.pop((method, path, query), None)
        if isinstance(reply, int):
            raise HTTPError(request.full_url, reply, "Unavailable", None, io.BytesIO(b"unavailable"))
        if reply is not None:
            return io.BytesIO(json.dumps(reply).encode())
        collection = CONNECTIONS if path.startswith(CONNECTIONS) else REPOSITORIES
        objects = self.connections if collection == CONNECTIONS else self.repositories
        if path == collection:
            if method == "POST":
                body["metadata"]["resourceVersion"] = "1"
                objects[body["metadata"]["name"]] = body
                return io.BytesIO()
            return io.BytesIO(json.dumps({"items": list(objects.values())}).encode())

        name = path.removeprefix(collection + "/")
        if method == "PUT":
            self.assertEqual(body["metadata"]["resourceVersion"], objects[name]["metadata"]["resourceVersion"])
            objects[name] = body
            return io.BytesIO()
        if method == "DELETE":
            del objects[name]
            return io.BytesIO()
        if name in objects:
            response = {key: value for key, value in objects[name].items() if key != "secure"}
            return io.BytesIO(json.dumps(response).encode())
        raise HTTPError(request.full_url, 404, "Not Found", None, io.BytesIO())

    def run_sidecar(self, *args):
        with (
            mock.patch.dict(os.environ, self.environment, clear=True),
            mock.patch("sys.argv", [str(SCRIPT), *args]),
            self.assertRaises(SystemExit) as result,
        ):
            runpy.run_path(str(SCRIPT), run_name="__main__", init_globals={"open": open_without_proc})
        return result.exception.code

    def write(self, text):
        (self.folder / "repositories.yaml").write_text(text, encoding="utf-8")

    def writes(self):
        return [(method, path, body) for method, path, body in self.requests if method != "GET"]

    def test_creates_updates_and_only_resends_changed_credentials(self):
        self.environment.update(
            GRAFANA_API_USERNAME="user",
            GRAFANA_API_PASSWORD="pass",
            REPOSITORY_SYNC_SKIP_TLS_VERIFY="true",
        )
        self.write(REPOSITORY + "secure:\n  token:\n    create: first\n")
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes()[-1][2]["secure"]["token"]["create"], "first")
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(len(self.writes()), 1)
        self.write(REPOSITORY.replace("title: Dashboards", "title: Renamed") + "secure:\n  token:\n    create: first\n")
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes()[-1][0], "PUT")
        self.assertNotIn("secure", self.writes()[-1][2])
        self.write(REPOSITORY + "secure:\n  token:\n    create: second\n")
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes()[-1][2]["secure"]["token"]["create"], "second")

    def test_pat_sync_survives_forbidden_connection_list_and_retries_cleanup(self):
        self.write(REPOSITORY + "secure:\n  token:\n    create: first\n")
        self.connections["old"] = managed("old")
        self.responses["GET", CONNECTIONS, SELECTOR] = 403
        self.assertEqual(self.run_sidecar(), 0)
        self.assertIn("dashboards", self.repositories)
        self.assertIn("old", self.connections)
        self.assertIn("skipping connection cleanup", self.logs.getvalue())

        self.assertEqual(self.run_sidecar(), 0)
        self.assertNotIn("old", self.connections)

    def test_forbidden_connection_list_fails_when_connection_is_declared_or_referenced(self):
        for manifest in (CONNECTION, REPOSITORY + "  connection:\n    name: external\n"):
            with self.subTest(manifest=manifest):
                self.write(manifest)
                self.responses["GET", CONNECTIONS, SELECTOR] = 403
                self.assertEqual(self.run_sidecar(), 1)

    def test_repository_only_sync_reports_connection_api_outage(self):
        self.write(REPOSITORY)
        self.responses["GET", CONNECTIONS, SELECTOR] = 503
        self.assertEqual(self.run_sidecar(), 1)

    def test_prunes_only_absent_managed_repositories_and_reports_delete_errors(self):
        self.repositories = {
            "dashboards": {"metadata": {"name": "dashboards", "resourceVersion": "1"}},
            "external": {"metadata": {"name": "external"}},
            "gone": managed("gone"),
            "deleting": {"metadata": {"name": "deleting", "labels": MANAGED, "deletionTimestamp": "now"}},
            "blocked": managed("blocked"),
        }
        self.responses["DELETE", REPOSITORIES + "/blocked", ""] = 403
        self.write(REPOSITORY)
        self.assertEqual(self.run_sidecar(), 1)
        self.assertEqual(set(self.repositories), {"dashboards", "external", "deleting", "blocked"})
        self.assertEqual(self.repositories["dashboards"]["metadata"]["labels"], MANAGED)
        self.assertIn("deleting repository blocked failed", self.logs.getvalue())

    def test_sends_connection_private_key_on_create_and_rotation_only(self):
        manifest = """apiVersion: provisioning.grafana.app/v0alpha1
kind: Connection
metadata:
  name: github-app
spec:
  title: GitHub App
  type: github
  github:
    appID: "123"
    installationID: "456"
secure:
  privateKey:
    create: fixture-key
"""
        self.write(manifest)
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes()[0][:2], ("POST", CONNECTIONS))
        self.assertEqual(self.writes()[0][2]["secure"], {"privateKey": {"create": "fixture-key"}})

        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(len(self.writes()), 1)

        renamed = manifest.replace("title: GitHub App", "title: Renamed GitHub App")
        self.write(renamed)
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes()[1][:2], ("PUT", CONNECTIONS + "/github-app"))
        self.assertNotIn("secure", self.writes()[1][2])

        self.write(renamed.replace("fixture-key", "rotated-fixture-key"))
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes()[2][:2], ("PUT", CONNECTIONS + "/github-app"))
        self.assertEqual(self.writes()[2][2]["secure"], {"privateKey": {"create": "rotated-fixture-key"}})
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(len(self.writes()), 3)

    def test_invalid_manifests_prevent_pruning(self):
        (self.folder / ".ignored").write_text("[", encoding="utf-8")
        (self.folder / "directory").mkdir()
        (self.folder / "broken.yaml").write_text("[", encoding="utf-8")
        documents = [
            REPOSITORY,
            REPOSITORY,
            REPOSITORY.replace("name: dashboards", "labels: {}"),
            REPOSITORY.replace("kind: Repository", "kind: Unsupported"),
        ]
        self.write("---\n".join(documents))
        self.repositories["old"] = managed("old")
        self.connections["old"] = managed("old")
        self.assertEqual(self.run_sidecar(), 1)
        self.assertEqual([method for method, _, _ in self.writes()], ["POST"])
        self.assertIn("old", self.repositories)
        self.assertIn("old", self.connections)
        self.assertIn("skipping document", self.logs.getvalue())
        self.assertIn("skipping deletion of repositories and connections", self.logs.getvalue())

    def test_creates_connection_before_repository_even_with_the_same_name(self):
        repository = REPOSITORY + "  connection:\n    name: dashboards\n"
        self.write(repository + "---\n" + CONNECTION)
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(
            [(method, path, body["kind"]) for method, path, body in self.writes()],
            [("POST", CONNECTIONS, "Connection"), ("POST", REPOSITORIES, "Repository")],
        )
        self.assertIn("dashboards", self.connections)
        self.assertIn("dashboards", self.repositories)

    def seed_resources(self):
        self.repositories["dashboards"] = managed("dashboards")
        self.repositories["dashboards"]["spec"] = {"connection": {"name": "github-app"}}
        self.connections["github-app"] = managed("github-app")

    def test_removes_repository_before_connection(self):
        self.seed_resources()
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes(), [
            ("DELETE", REPOSITORIES + "/dashboards", None),
            ("DELETE", CONNECTIONS + "/github-app", None),
        ])

    def paginate_managed(self, path, objects, second_page_status=None):
        remaining = list(objects.values())
        objects["old"] = managed("old")
        token = "next+/=&"
        second = SELECTOR + "&" + urlencode({"continue": token})
        self.responses["GET", path, SELECTOR] = {"items": [objects["old"]], "metadata": {"continue": token}}
        self.responses["GET", path, second] = second_page_status or {"items": remaining}

    def test_prunes_all_managed_pages_before_moving_to_connections(self):
        self.seed_resources()
        self.paginate_managed(REPOSITORIES, self.repositories)
        self.paginate_managed(CONNECTIONS, self.connections)
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes(), [
            ("DELETE", REPOSITORIES + "/old", None),
            ("DELETE", REPOSITORIES + "/dashboards", None),
            ("DELETE", CONNECTIONS + "/old", None),
            ("DELETE", CONNECTIONS + "/github-app", None),
        ])

    def test_does_not_prune_incomplete_repository_list(self):
        self.seed_resources()
        self.paginate_managed(REPOSITORIES, self.repositories, 503)
        self.assertEqual(self.run_sidecar(), 1)
        self.assertEqual(self.writes(), [])

    def test_does_not_prune_incomplete_connection_list(self):
        for status in (403, 503):
            with self.subTest(status=status):
                self.requests.clear()
                self.seed_resources()
                self.paginate_managed(CONNECTIONS, self.connections, status)
                self.assertEqual(self.run_sidecar(), 1)
                self.assertEqual(self.writes(), [("DELETE", REPOSITORIES + "/dashboards", None)])

    def test_keeps_connection_when_repository_removal_fails(self):
        self.seed_resources()
        self.responses["DELETE", REPOSITORIES + "/dashboards", ""] = 403
        self.assertEqual(self.run_sidecar(), 1)
        self.assertEqual(self.writes(), [("DELETE", REPOSITORIES + "/dashboards", None)])

    def test_keeps_connection_referenced_by_unmanaged_repository(self):
        self.seed_resources()
        self.repositories["external"] = LIVE_REPOSITORY
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes(), [("DELETE", REPOSITORIES + "/dashboards", None)])

    def test_keeps_connection_referenced_on_later_page(self):
        self.seed_resources()
        self.responses["GET", REPOSITORIES, ""] = {"items": [], "metadata": {"continue": "next"}}
        self.responses["GET", REPOSITORIES, "continue=next"] = {"items": [LIVE_REPOSITORY]}
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes(), [("DELETE", REPOSITORIES + "/dashboards", None)])

    def test_keeps_connection_when_live_references_cannot_be_listed(self):
        self.seed_resources()
        self.responses["GET", REPOSITORIES, ""] = 503
        self.assertEqual(self.run_sidecar(), 1)
        self.assertEqual(self.writes(), [("DELETE", REPOSITORIES + "/dashboards", None)])

    def test_removes_connection_after_asynchronous_repository_deletion(self):
        self.seed_resources()
        self.environment["REPOSITORY_SYNC_TIMEOUT"] = "10"
        self.responses["GET", REPOSITORIES, ""] = {"items": [TERMINATING]}
        self.assertEqual(self.run_sidecar(), 0)
        self.sleep.assert_called_once_with(1)
        self.assertNotIn("github-app", self.connections)

    def test_keeps_connection_when_repository_deletion_times_out(self):
        self.seed_resources()
        self.responses["GET", REPOSITORIES, ""] = {"items": [TERMINATING]}
        self.assertEqual(self.run_sidecar(), 1)
        self.assertEqual(self.writes(), [("DELETE", REPOSITORIES + "/dashboards", None)])

    def test_does_not_wait_for_deletion_if_another_repository_uses_connection(self):
        self.seed_resources()
        self.responses["GET", REPOSITORIES, ""] = {"items": [TERMINATING, LIVE_REPOSITORY]}
        self.assertEqual(self.run_sidecar(), 0)
        self.sleep.assert_not_called()
        self.assertEqual(self.writes(), [("DELETE", REPOSITORIES + "/dashboards", None)])

    def test_preserves_unmanaged_connection_without_a_manifest(self):
        self.connections["external"] = {"metadata": {"name": "external"}}
        self.responses["GET", REPOSITORIES, ""] = 503
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes(), [])
        self.assertIn("external", self.connections)

    def test_unrelated_repository_deletion_does_not_block_connection_cleanup(self):
        self.repositories["external"] = {
            "metadata": {"name": "external", "deletionTimestamp": "now"},
            "spec": {"connection": {"name": "external-app"}},
        }
        self.connections["old"] = managed("old")
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(self.writes(), [("DELETE", CONNECTIONS + "/old", None)])

    def test_recovers_from_failed_connection_creation_without_pruning(self):
        dependent = REPOSITORY + "  connection:\n    name: dashboards\n"
        independent = REPOSITORY.replace("name: dashboards", "name: independent")
        self.write("---\n".join([dependent, independent, CONNECTION]))
        self.repositories["old"] = managed("old")
        self.repositories["old"]["spec"] = {"connection": {"name": "old"}}
        self.connections["old"] = managed("old")
        self.responses["POST", CONNECTIONS, ""] = 403

        self.assertEqual(self.run_sidecar(), 1)
        self.assertIn("applying connection dashboards failed", self.logs.getvalue())
        self.assertIn("skipping repository dashboards", self.logs.getvalue())
        self.assertEqual(set(self.repositories), {"old", "independent"})
        self.assertIn("old", self.connections)

        self.requests.clear()
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(
            [(method, path) for method, path, _ in self.writes()],
            [
                ("POST", CONNECTIONS),
                ("POST", REPOSITORIES),
                ("DELETE", REPOSITORIES + "/old"),
                ("DELETE", CONNECTIONS + "/old"),
            ],
        )
        self.assertEqual(set(self.repositories), {"dashboards", "independent"})

    def test_failed_key_rotation_skips_only_repositories_using_that_connection(self):
        connection = CONNECTION + "secure:\n  privateKey:\n    create: first\n"
        self.write(connection)
        self.assertEqual(self.run_sidecar(), 0)

        dependent = REPOSITORY.replace("name: dashboards", "name: reports") + "  connection:\n    name: dashboards\n"
        other = REPOSITORY + "  connection:\n    name: external\n"
        self.connections["external"] = {"metadata": {"name": "external"}}
        self.write("---\n".join([dependent, other, connection.replace("first", "second")]))
        self.responses["PUT", CONNECTIONS + "/dashboards", ""] = 403
        self.assertEqual(self.run_sidecar(), 1)
        self.assertEqual(set(self.repositories), {"dashboards"})
        self.assertEqual(self.connections["dashboards"]["secure"]["privateKey"]["create"], "first")

        self.requests.clear()
        self.assertEqual(self.run_sidecar(), 0)
        self.assertEqual(
            [(method, path) for method, path, _ in self.writes()],
            [("PUT", CONNECTIONS + "/dashboards"), ("POST", REPOSITORIES)],
        )
        self.assertEqual(self.connections["dashboards"]["secure"]["privateKey"]["create"], "second")
        self.assertEqual(set(self.repositories), {"dashboards", "reports"})

    def test_reports_failed_lookup_without_posting(self):
        self.write(REPOSITORY)
        self.repositories["old"] = managed("old")
        self.responses["GET", REPOSITORIES + "/dashboards", ""] = 403
        self.health = iter([OSError("health server unavailable")])
        self.assertEqual(self.run_sidecar(), 1)
        self.assertEqual(self.writes(), [])
        self.assertIn("applying repository dashboards failed", self.logs.getvalue())

    def test_waits_until_initial_sync_finishes_then_retries_grafana(self):
        self.health = iter([HTTPError("/healthz", 503, "Not Ready", None, io.BytesIO(b"NOT READY")), 200])
        self.assertEqual(self.run_sidecar(), 0)
        self.launch.assert_called_once()
        self.assertEqual(self.launch.call_args.args[0][-1], "--deferred")
        self.assertEqual(self.requests, [])
        self.responses["GET", REPOSITORIES, "limit=1"] = 503
        self.assertEqual(self.run_sidecar("--deferred"), 0)
        self.sleep.assert_called_once_with(1)

    def test_returns_error_if_initial_sync_never_finishes(self):
        self.health = iter([503])
        self.assertEqual(self.run_sidecar("--deferred"), 1)
        self.assertEqual(self.requests, [])
        self.assertIn("initial sidecar sync not available", self.logs.getvalue())

    def test_does_not_start_second_deferred_sync(self):
        with (self.folder / ".repository-sync.deferred").open("w") as marker:
            fcntl.flock(marker, fcntl.LOCK_EX | fcntl.LOCK_NB)
            self.assertEqual(self.run_sidecar("--deferred"), 0)
        self.assertEqual(self.requests, [])

    def test_returns_error_if_grafana_is_unavailable(self):
        self.responses["GET", REPOSITORIES, "limit=1"] = 503
        self.assertEqual(self.run_sidecar(), 1)
        self.assertIn("sync failed", self.logs.getvalue())

    def test_loading_script_as_module_does_not_sync(self):
        log = io.StringIO()
        with mock.patch("builtins.open", return_value=log) as opened:
            module = runpy.run_path(str(SCRIPT))
        self.assertIs(module["LOG"], log)
        opened.assert_called_once_with("/proc/1/fd/1", "a", buffering=1)
        self.assertEqual(self.requests, [])
