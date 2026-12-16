#!/usr/bin/env python3
"""gate_audits.py - THE GATE'S AUDITS: the checks over the tree that no compiler test can make and that guard what the
compiler tests read or what the compiler emits. The gate (scripts/gate.py) runs them concurrently beside its build and
test hosts; a red one stops the test hosts and ends the gate RED. Each needs no build."""
from __future__ import annotations

#: ⛔ THE AUDITS, in order: THE list for the gate (build-local.ps1 and .sh carry no copy). Each guards compiler behavior
#: or the data the compiler tests read; nothing here checks process, prose or history.
AUDITS = (
    # every repository read a test assembly's sources spell lies in its target's declared inputs
    # (scripts/build_targets.json), so a target the gate finds up to date at its key cannot have read a path its key left
    # out: without it a compiler change could skip the tests that read it.
    ("BUILD TARGETS", ["scripts/buildgraph.py", "check"]),
    # the conformance suite's generator refuses a malformed test (its header, its rules, its control, its expected
    # outputs, the portability lint) reading only the tree (DESIGN-conformance-suite.md section 9): the suite is what the
    # Conformance tests run, so a malformed case is red here in a second, before the test hosts end.
    ("CONFORMANCE SUITE", ["conformance-suite/harness/generate.py", "--check"]),
    # every edition gate of the compiler (a construct catalogue window, a grammar version predicate) rests on an edge the
    # rule lineage proves: a start on a NEW or CHANGED rule, an end on a REMOVED or CHANGED one. It decides which source
    # each edition accepts.
    ("EDITION GATES", ["scripts/spec/edition_gates.py", "--check"]),
    # RuleChains.g.cs, compiled into WiseOwl.Cobol.Editions and read by the diagnostics' citations at COBOL-85
    # (EditionInfo.Cite), is the generator's output from the 1985 change records, and no call site writes by hand the 1985
    # rule the chain derives.
    ("RULE CHAINS", ["scripts/spec/rule_chains.py", "--check"]),
)


#: The audits-only run's verdict line (scripts/gate.py `audits_only`): what an implementer quotes before
#: READY and what the train's pre-check reads (scripts/orchestrator/train.py `parse_audits`), one spelling for both.
AUDITS_VERDICT = "=== GATE AUDITS: "
#: The named audits' line for a name the tree's gate has no audit of (scripts/gate.py `named_audits`), which the probe
#: reads as ABSENT (scripts/probe.py `audit_outcomes`): one spelling for both.
ABSENT_AUDIT = "=== {name}: ABSENT (no audit of this tree's gate is named so) ==="
