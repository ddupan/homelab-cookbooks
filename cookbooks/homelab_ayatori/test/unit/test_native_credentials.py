"""ayatori-native-credentials as a process: stand-ins for spire-agent and systemctl on PATH,
Bao as a local HTTP server. Kitchen has no Bao, so its runs never reach this script."""
import grp
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import threading
import unittest

SCRIPT = Path(__file__).parents[2] / 'files/ayatori-native-credentials'


class FakeBao(BaseHTTPRequestHandler):
    def _reply(self, body):
        if body is None:
            self.send_response(204)
            self.end_headers()
            return
        data = json.dumps(body).encode()
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        self.rfile.read(int(self.headers.get('Content-Length', 0)))
        if self.path == '/v1/auth/jwt-spire/login':
            self._reply({'auth': {'client_token': 'token'}})
        elif self.path.startswith('/v1/pki/sign/'):
            self._reply({'data': {'certificate': 'CERT', 'ca_chain': ['CA'], 'issuing_ca': 'CA'}})
        else:
            self._reply(None)

    def do_GET(self):
        self._reply({'data': {'data': {'api_key': 'KEY'}}})

    def log_message(self, *args):
        pass


def stand_in(path, body):
    path.write_text('#!/bin/sh\n' + body)
    path.chmod(0o755)


# The script hands its files to root:<group>, as on the node.
@unittest.skipUnless(os.geteuid() == 0, 'needs root to chown')
class FirstRunTests(unittest.TestCase):
    def setUp(self):
        self.server = HTTPServer(('127.0.0.1', 0), FakeBao)
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.addCleanup(self.server.shutdown)
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.dir = Path(tmp.name)
        bin_dir = self.dir / 'bin'
        bin_dir.mkdir()
        stand_in(bin_dir / 'spire-agent', 'echo \'[{"svids": [{"svid": "jwt"}]}]\'\n')
        stand_in(bin_dir / 'systemctl', f'echo "$@" >> {self.dir}/systemctl.log\nexit "$SYSTEMCTL_RC"\n')
        (self.dir / 'tls').mkdir()
        self.config = self.dir / 'credentials.json'
        self.config.write_text(json.dumps({
            'bao': f'http://127.0.0.1:{self.server.server_port}', 'bao_role': 'role', 'pki_role': 'pki',
            'hostname': 'ayatori-native.test', 'tls_dir': str(self.dir / 'tls'),
            'group': grp.getgrgid(os.getgid()).gr_name, 'ttl': '1440h', 'renew_before_seconds': 86400,
            'secrets': [{'path': 'kv/data/k8s/powerdns', 'field': 'api_key', 'file': str(self.dir / 'key')}],
            'restart': 'ayatori-native.service',
        }))
        self.path = f"{bin_dir}:{os.environ['PATH']}"

    def run_script(self, systemctl_rc):
        return subprocess.run([sys.executable, str(SCRIPT), '--config', str(self.config)], capture_output=True, text=True,
                              timeout=60, env={'PATH': self.path, 'SYSTEMCTL_RC': str(systemctl_rc)})

    def test_first_run_before_the_control_plane_unit_exists(self):
        # systemctl exits 5 when the unit is not loaded: the recipe creates the container after this run.
        r = self.run_script(5)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual((self.dir / 'tls/ca.crt').read_text(), 'CA\n')
        self.assertEqual((self.dir / 'key').read_text(), 'KEY')
        self.assertEqual((self.dir / 'systemctl.log').read_text(), 'try-restart ayatori-native.service\n')

    def test_restart_failure_is_reported(self):
        r = self.run_script(1)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn('try-restart', r.stderr)


if __name__ == '__main__':
    unittest.main()
