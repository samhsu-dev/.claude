"""Tests of the rules gate's reading of logged shell commands."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))

import codex_rules  # noqa: E402


class ReadInLogTest(unittest.TestCase):
    RULE = Path("/home/u/.codex/rules/workflow/committing.md")

    def test_literal_path_is_read(self):
        self.assertTrue(codex_rules.read_in_log(self.RULE, ["cat /home/u/.codex/rules/workflow/committing.md"]))

    def test_path_through_assigned_variable_is_read(self):
        command = "/bin/bash -lc 'H=/home/u/.codex; cat $H/AGENTS.md $H/rules/workflow/committing.md'"
        self.assertTrue(codex_rules.read_in_log(self.RULE, [command]))

    def test_path_through_chained_and_braced_variables_is_read(self):
        command = "P=/home/u; H=$P/.codex; cat ${H}/rules/workflow/{committing,decisions}.md"
        self.assertTrue(codex_rules.read_in_log(self.RULE, [command]))

    def test_unassigned_variable_is_not_read(self):
        self.assertFalse(codex_rules.read_in_log(self.RULE, ["cat $H/rules/workflow/committing.md"]))

    def test_other_file_is_not_read(self):
        self.assertFalse(codex_rules.read_in_log(self.RULE, ["H=/home/u/.codex; cat $H/rules/workflow/decisions.md"]))


if __name__ == "__main__":
    unittest.main()
