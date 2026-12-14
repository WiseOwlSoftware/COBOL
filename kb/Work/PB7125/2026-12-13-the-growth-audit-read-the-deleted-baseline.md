# PB7125 — the pin growth audit read the deleted one-file baseline at the base, in a shape its reader no longer reads

## What happened

The third integration's first gate (run 000001-20261214T041057Z, head cddbf535f4, base 2aa4ca44cc) ended RED two minutes
forty seconds after it started, before the slot, the build or any host:

    ⛔ pin_growth.py: NOT RUN: conformance-suite/baselines/gnucobol.json is not a verdicts pin: ValueError: not one baseline entry, {"verdict": <verdict>}
    === BUILD-LOCAL GATE: RED — PIN GROWTH RED — fail-fast: an audit was RED before any test host started: NO TEST RAN ===

## Why

`main` at 2aa4ca44cc declares `conformance-suite/baselines/` a pin of kind `verdicts` and holds every verdict in one
file, `baselines/gnucobol.json`, which its `verdict_entries` reads. This branch records one file per test, deletes the
one file, and gives `verdict_entries` the new shape under the same kind. `pin_growth.check` read every changed pin file
at the base where the base declares it of the kind it is judged as, so it parsed the deleted one file with the new
reader, and the reader refused it.

The audit's own rule needs no such read: "an entry removed, kept or moved passes", and a deleted file can add none.

## Why no check before the gate showed it

The branch's own cases plant a base in the new shape. The audit run alone before the gate
(`gate.py --audits-only` at 07f901175a) was GREEN, and it measured from a merge base, d823c0b65a, whose tree has no
pin declaration: nothing is read at a base that declares no pin. The merge of `main` at 2aa4ca44cc that followed
changed no file of the branch (the tree was the same before and after) and moved the merge base to a tree that does
declare the pin. A base-scoped audit's verdict is for a head and a base; the audits were not run again at the new
base before the gate.

## The fix

`scripts/pin_growth.py` `check` reads a changed pin file at the base only where the change keeps it. A file the change
deletes is read at neither end. The module's words say so.

## Proof

- The real tree: `python scripts/pin_growth.py` before the fix is the refusal above; after it,
  `=== PIN GROWTH: GREEN — 3118 entr(ies) added in 3098 pin file(s) the change touches since 2aa4ca44cc73, each with its decision ===`.
- `scripts/selftests/pin_growth/test_pin_growth.py` case_k plants this migration: the base declares the directory and
  holds the one file; the change deletes it and records a file per test. It passes, counting the one entry recorded.
  The control keeps the one file and changes it: read at both ends, it is NOT RUN as no pin of its kind. An entry
  recorded with no verdict beside the deleted file is still refused.
