#!/usr/bin/env python3
"""The audits' own checks on the real tree and on planted ones: ONE SHAPE and the CI invariant (DESIGN-orchestrator-loop.md section 16.2, kb/Work PB5432; kb/Work PB1708, PB1721, PB3022, PB3536, PB4328, PB4395)."""

import sys

from fixtures import audit_shape_arms
import selftest_cases
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
REPO = gate_mod.REPO
from gate_audits import ci_audit_group_findings, ci_audits_not_in_gate


def case_00_one_shape_kb_work_pb3022_audit_names(expect):
    shape = audit_shape_arms()
    expect("ONE SHAPE (kb/Work PB3022): the audit names every line of the live trees that tells anyone to run a gate mode, "
        "skips history and frozen evidence, and finds the tree it walks", shape == "", shape)
    planted_ci = ("jobs:\n  audits:\n    runs-on: ubuntu-latest\n    steps:\n      - run: git submodule update --init sub/a\n"
                  "      - run: |\n          python3 scripts/a.py --check\n          python3 scripts/devlog.py check\n"
                  "      # python3 scripts/commented.py\n      - run: python3 scripts/b.py\n")
    planted_gate_audits = (("A", ["scripts/a.py", "--check"]),)
    planted_elsewhere = {"scripts/devlog.py": "x", "scripts/gone.py": "x"}
    planted_audits = ci_audits_not_in_gate(planted_ci, planted_gate_audits, (), planted_elsewhere, 3, "sub/a")
    expect("the CI invariant (kb/Work PB1957 row 44): a CI audit the gate does not run, a submodule it does not make ready "
        "and a recorded exception CI no longer runs are each named; a recorded exception CI runs and a commented-out "
        "command are not", planted_audits == [
            "CI's audits job runs scripts/b.py and the gate's AUDITS do not",
            "CI's audits job makes the submodule sub/a ready and the gate's AUDIT_PREREQUISITES do not",
            "scripts/gone.py is recorded as running elsewhere (CI_AUDITS_ELSEWHERE) but CI's audits job no longer runs it"],
        str(planted_audits))
    blind = ci_audits_not_in_gate(planted_ci, planted_gate_audits, (), planted_elsewhere, 4, "sub/z")[:2]
    expect("a reading of CI's audits job that saw too few commands, or not the submodule it must make ready, is a finding, "
        "never a clean answer over nothing", blind == [
            "CI's audits job runs only 3 `python3 <script>` commands: the reading is broken",
            "CI's audits job no longer makes sub/z ready: the reading is broken"], str(blind))
    real_ci = ci_audits_not_in_gate((REPO / ".github" / "workflows" / "build-and-test.yml").read_text(encoding="utf-8"))
    expect("THE REAL TREE: every command of CI's audits job is a gate audit, an audit prerequisite or a recorded exception "
        "(the next audit CI gains reaches the gate; kb/Work PB4395 moved this from a compiler test)", real_ci == [],
        str(real_ci))


def case_01_audits_matrix_partition_kb_work_pb6581(expect):
    groups = {"x": ("A",), "y": ("B",)}
    gate_two = (("A", ["scripts/a.py"]), ("B", ["scripts/b.py"]))
    matrix_ci = ("jobs:\n  audits:\n    strategy:\n      matrix:\n        group: [x, y]\n    steps:\n"
                 "      - if: ${{ !cancelled() && matrix.group == 'x' }}\n        run: python3 scripts/a.py\n"
                 "      - if: ${{ !cancelled() && matrix.group == 'y' }}\n        run: python3 scripts/b.py\n")
    clean = ci_audit_group_findings(matrix_ci, gate_two, groups, {})
    wrong_leg = ci_audit_group_findings(matrix_ci.replace("== 'y'", "== 'x'"), gate_two, groups, {})
    no_leg = ci_audit_group_findings(matrix_ci.replace(" && matrix.group == 'y'", ""), gate_two, groups, {})
    missing_leg = ci_audit_group_findings(matrix_ci.replace("[x, y]", "[x]"), gate_two, groups, {})
    unplaced = ci_audit_group_findings(matrix_ci, gate_two + (("C", ["scripts/c.py"]),), groups | {"z": ("A", "Q")}, {})
    expect("the audits matrix partition (kb/Work PB6581): a step in its audit's leg is clean; a step in another leg, a step "
        "in every leg, a leg the matrix lacks, an audit in no group, one in two groups and a group naming no audit are each a "
        "finding", (clean, len(wrong_leg), len(no_leg), len(missing_leg), sorted(unplaced)) == ([], 1, 1, 1, [
            "AUDIT_GROUPS names Q, which is no audit", "CI's audits job runs the legs ['x', 'y'], AUDIT_GROUPS has ['x', 'y', 'z']",
            "audit A is in more than one AUDIT_GROUPS group", "audit C is in no AUDIT_GROUPS group"]),
        str((clean, wrong_leg, no_leg, missing_leg, unplaced)))
    real_groups = ci_audit_group_findings((REPO / ".github" / "workflows" / "build-and-test.yml").read_text(encoding="utf-8"))
    expect("THE REAL TREE: AUDIT_GROUPS partitions AUDITS and each step of CI's audits job runs in the leg that owns its audit "
        "(a new audit lands in exactly one leg)", real_groups == [], str(real_groups))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
