# ABOUTME: Static checks on the harness: pinned versions and one template for every runtime.
# ABOUTME: tests/e2e/test_lab.py covers the running lab and needs a KVM host.

import re
import subprocess
import unittest
from pathlib import Path

HARNESS = Path(__file__).resolve().parent.parent / "harness"


class PinTest(unittest.TestCase):
    def setUp(self):
        text = (HARNESS / "versions.env").read_text(encoding="utf-8")
        self.pins = dict(re.findall(r"^(\w+)=(.+)$", text, re.M))

    def test_images_carry_a_digest(self):
        for key in ("NODE_IMAGE", "WORKLOAD_IMAGE"):
            with self.subTest(key=key):
                self.assertRegex(self.pins[key], r"@sha256:[0-9a-f]{64}$")

    def test_checksums_are_sha256(self):
        keys = [k for k in self.pins if k.endswith("SHA256")]
        self.assertEqual(len(keys), 5)
        for key in keys:
            with self.subTest(key=key):
                self.assertRegex(self.pins[key], r"^[0-9a-f]{64}$")


class TemplateTest(unittest.TestCase):
    def test_runtime_is_the_only_placeholder_besides_the_image(self):
        text = (HARNESS / "manifests" / "sandbox.yaml.tmpl").read_text(encoding="utf-8")
        body = "\n".join(l for l in text.splitlines() if not l.lstrip().startswith("#"))
        self.assertEqual(set(re.findall(r"@\w+@", body)), {"@RUNTIME@", "@IMAGE@"})
        self.assertIn('runtimeClassName: "@RUNTIME@"', body)


class ScriptTest(unittest.TestCase):
    def test_unknown_command_fails_with_usage(self):
        run = subprocess.run([HARNESS / "lab.sh", "nope"], capture_output=True, text=True)
        self.assertEqual(run.returncode, 1)
        self.assertIn("usage:", run.stderr)


if __name__ == "__main__":
    unittest.main()
