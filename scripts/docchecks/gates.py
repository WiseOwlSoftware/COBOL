"""docchecks/gates.py — THE GATE AUDITS THAT ARE SCRIPTS OF THEIR OWN: a register, a catalog or a generated file held to what
it is derived from.

Each entry is a command that exits 0 when its data is true. `doc_audits.py --check` runs every one, each in a process of its
own beside the checks of this process, so a script that calls itself a gate audit is run by the one command a push needs. An
audit belongs here when it is green on main, needs no build and no licensed PDF, and takes under a minute; `generate.py --check`,
`work.py check` and `audit_witness_loss.py --check` are the other static checks of the `gate` skill and run beside this one.
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

from . import common
from .common import Check

#: Each audit's name and command, the longest first: they share the processes `doc_audits.py` gives them.
AUDITS: tuple[tuple[str, tuple[str, ...]], ...] = (
    ("DOC CITATIONS: every quotation stands in the clause it is cited from", ("scripts/spec/audit_doc_citations.py", "--check")),
    # every test accepted at an edition with a point catalog has its points recorded from its text, the catalog and the
    # reading (`coverage.py --record`, on a built tree), or `suite_status.py --edition E` reads ERROR
    ("POINTS RECORD 2002", ("conformance-suite/harness/coverage.py", "--edition", "2002", "--check")),
    ("POINTS RECORD 85", ("conformance-suite/harness/coverage.py", "--edition", "85", "--check")),
    ("LINEAGE READS: every kept row's own test runs at its edition", ("scripts/spec/lineage_reads.py", "--check")),
    ("VARIANTS of every edition edge: cited, judged once, refuted once", ("scripts/spec/audit_variants.py", "--check")),
    ("RETIRED NAMES are gone", ("scripts/rename_retired_names.py", "--check")),
    ("DIAGNOSTIC PREFIX: no code with the former one", ("scripts/rename_diagnostic_prefix.py", "--check")),
    ("DERIVATIONS of the inventory are complete", ("scripts/spec/audit_derivations.py", "--check")),
    ("STANDARD STREAMS: every Python entry point puts them in UTF-8", ("scripts/standard_streams.py", "--check")),
    ("LINE ENDINGS: LF in every tracked text file and from every Python writer", ("scripts/line_endings.py", "--check")),
    ("RULE CATALOGS are what the texts yield", ("scripts/spec/extract_rule_catalog.py", "--held", "--check")),
    ("CROSSWALK 85: every file agrees with its program", ("conformance-suite/harness/crosswalk.py", "--check")),
    ("INVENTORY VIEW of every held edition", ("scripts/spec/inventory_view.py", "--check")),
    ("LINEAGE EDGE: the pairs are current and every read fits", ("scripts/spec/lineage_edge.py", "--check")),
    ("ISO RULE CHAINS are what the texts yield, every run-time citation with its older ones", ("scripts/spec/iso_rule_chains.py", "--check")),
    ("EDITION GATES rest on rules that change", ("scripts/spec/edition_gates.py", "--check")),
    ("DIAGNOSTIC ROWS are valid and yield the descriptors", ("scripts/gen_diagnostics.py", "--check")),
    ("RULE CHAINS are what the catalogs yield", ("scripts/spec/rule_chains.py", "--check")),
    ("MARGIN LEVELS 2023", ("scripts/spec/measure_margin_levels.py", "--edition", "2023", "--check")),
    ("MARGIN LEVELS 2014", ("scripts/spec/measure_margin_levels.py", "--edition", "2014", "--check")),
    ("MARGIN LEVELS 2002", ("scripts/spec/measure_margin_levels.py", "--edition", "2002", "--check")),
    ("MARGIN LEVELS 1985", ("scripts/spec/measure_margin_levels.py", "--edition", "1985", "--check")),
    ("POINT CATALOG 85", ("conformance-suite/harness/points.py", "--edition", "85", "--check")),
    ("POINT CATALOG 2002", ("conformance-suite/harness/points.py", "--edition", "2002", "--check")),
    ("SCHEMA READERS: one reader of the inventory schema", ("scripts/spec/schema_readers.py", "--check")),
    ("ANNEX A.1 determinations: their items, their tests and their places", ("scripts/spec/audit_annex_a1.py", "--check")),
    ("LINEAGE SCREEN 2002 is current", ("scripts/spec/lineage_screen.py", "--check")),
    ("LINEAGE CANDIDATES are current", ("scripts/spec/lineage.py", "--candidates", "--check")),
    ("ROW FIELDS are the seed with the decisions over it", ("scripts/spec/row_fields.py", "--check")),
    ("FIGURES 1985: every verdict names its block", ("scripts/spec/sweep_figures.py", "--edition", "1985", "--identity")),
    ("EVIDENCE SUPERSESSION is recorded", ("scripts/spec/audit_evidence_supersession.py", "--check")),
    ("TEXT LAYER 1985 is current", ("scripts/spec/text_layer_diff.py", "--edition", "1985", "--check")),
    ("TEXT LAYER 2002 is current", ("scripts/spec/text_layer_diff.py", "--edition", "2002", "--check")),
    ("RECONCILIATION LEDGER 2002 is the merge", ("scripts/spec/merge_reconciliation.py", "--edition", "2002", "--check")),
    ("RECONCILIATION LEDGER 2014 is the merge", ("scripts/spec/merge_reconciliation.py", "--edition", "2014", "--check")),
    ("GNUCOBOL REGISTERS: every record meets its bar, every link holds, and each edition's register is current",
     ("scripts/spec/gnucobol_register.py", "--check")),
    ("FACILITIES resolve", ("scripts/spec/facility.py", "--check")),
    ("ANNEX A.2 of 2023: the undefined items are current", ("scripts/spec/extract_annex_a2.py", "--check")),
    ("ANNEX B AND C DATA are current", ("scripts/spec/gen_annex_bc.py", "--check")),
    ("INTRINSIC CITATIONS are current", ("scripts/spec/gen_intrinsic_citation_concordance.py", "--check")),
    ("VS CODE GRAMMAR is what the word tables yield", ("scripts/vscode/grammar.py", "--check")),
    ("PUBLIC API BASELINES list no symbol twice", ("scripts/public_api_baselines.py", "--check")),
)
#: The lines of a red audit that are shown: the end of its output, where its verdict is.
SHOWN = 30


def run(root: Path, command: tuple[str, ...]) -> list[str]:
    """One finding when `command` (a script of the tree `root` and its arguments) does not exit 0, else none."""
    done = subprocess.run([sys.executable, str(root / command[0]), *command[1:]], cwd=root, capture_output=True,
                          env={**os.environ, "PYTHONIOENCODING": "utf-8"})
    if done.returncode == 0:
        return []
    said = [ln for ln in (done.stdout + b"\n" + done.stderr).decode("utf-8", "replace").splitlines() if ln.strip()]
    left_out = [f"… {len(said) - SHOWN} line(s) before these"] if len(said) > SHOWN else []
    return ["\n         ".join([f"`python {' '.join(command)}` exits {done.returncode}", *left_out, *(ln[:600] for ln in said[-SHOWN:])])]


def _check(name: str, command: tuple[str, ...]) -> Check:
    return Check(name, lambda root: run(root, command), apart=True)


CHECKS = tuple(_check(name, command) for name, command in AUDITS)


def self_test() -> list[str]:
    from scratch_repo import scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    root = scratch_dir("docchecks-gates-")
    (root / "true.py").write_text("print('fine')\n", encoding="utf-8", newline="\n")
    (root / "drift.py").write_text("import sys\nprint('\\n'.join(f'line {n}' for n in range(40)))\nprint('RED §1')\nsys.exit(1)\n", encoding="utf-8", newline="\n")
    drift = "".join(run(root, ("drift.py", "--check")))
    return common.self_test_arms([
        ("an audit that exits 0 has no finding", run(root, ("true.py",)), []),
        ("one that does not is one finding naming its command and its verdict",
         (drift.startswith("`python drift.py --check` exits 1"), drift.endswith("RED §1"), "line 10" in drift, "line 11\n" in drift),
         (True, True, False, True)),
        ("an audit whose script is gone is a finding", len(run(root, ("gone.py",))), 1),
        ("every audit is a script the repository holds",
         [c[0] for _, c in AUDITS if not (Path(__file__).resolve().parents[2] / c[0]).is_file()], []),
        ("no audit is listed twice", len({c for _, c in AUDITS}), len(AUDITS)),
    ])
