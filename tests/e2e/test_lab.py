# ABOUTME: End-to-end test: brings the lab up, proves each runtime, and tears it down.
# ABOUTME: Run with `python3 -B -m unittest discover -s tests/e2e` on a Linux host with /dev/kvm.

import subprocess
import unittest
from pathlib import Path

LAB = Path(__file__).resolve().parent.parent.parent / "harness" / "lab.sh"


class LabTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.addClassCleanup(subprocess.run, [LAB, "down"], check=True)
        subprocess.run([LAB, "up"], check=True)

    def test_each_runtime_is_proven_inside_and_on_the_node(self):
        run = subprocess.run([LAB, "smoke"], capture_output=True, text=True)
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.assertEqual(run.stdout.count("PASS "), 12, run.stdout)
        print(run.stdout)


if __name__ == "__main__":
    unittest.main()
