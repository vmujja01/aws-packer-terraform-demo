import os
from pathlib import Path
import subprocess
import tempfile
import unittest


INSTALLER = Path(__file__).parents[1] / "packer" / "scripts" / "install-nginx.sh"


class InstallNginxTests(unittest.TestCase):
    def run_installer(self, available_commands):
        with tempfile.TemporaryDirectory() as temp_dir:
            command_dir = Path(temp_dir)
            log_file = command_dir / "commands.log"

            for command in available_commands:
                stub = command_dir / command
                stub.write_text(
                    '#!/bin/sh\n'
                    'printf "%s %s\\n" "${0##*/}" "$*" >> "$CALL_LOG"\n'
                )
                stub.chmod(0o755)

            result = subprocess.run(
                ["/bin/bash", str(INSTALLER)],
                env={
                    **os.environ,
                    "PATH": temp_dir,
                    "CALL_LOG": str(log_file),
                },
                capture_output=True,
                text=True,
                check=False,
            )
            calls = log_file.read_text().splitlines() if log_file.exists() else []
            return result, calls

    def test_amazon_linux_installs_and_starts_nginx_with_dnf(self):
        result, calls = self.run_installer(
            ["dnf", "apt-get", "systemctl", "nginx"]
        )

        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("dnf -y update", calls)
        self.assertIn("dnf -y install nginx", calls)
        self.assertNotIn("apt-get update", calls)
        self.assertIn("systemctl enable nginx", calls)
        self.assertIn("systemctl start nginx", calls)
        self.assertIn("systemctl is-active --quiet nginx", calls)
        self.assertIn("nginx -t", calls)

    def test_ubuntu_installs_and_starts_nginx_with_apt(self):
        result, calls = self.run_installer(["apt-get", "systemctl", "nginx"])

        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("apt-get update", calls)
        self.assertIn("apt-get install -y nginx", calls)
        self.assertIn("systemctl enable nginx", calls)
        self.assertIn("systemctl start nginx", calls)
        self.assertIn("nginx -t", calls)

    def test_unsupported_os_fails_without_installing(self):
        result, calls = self.run_installer([])

        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Unsupported operating system", result.stderr)
        self.assertEqual(calls, [])


if __name__ == "__main__":
    unittest.main()
