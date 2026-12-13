## The COBOL-85 suite learns the implementor-only witness kind: a row no portable program can show is ruled, not owed for ever

kb/Work PB7141 (decision), for kb/Work PB7024's step 2. Some 1985 rows have no portable witness at all: every effect a
program can show of them is the implementor's (the message control system's queues, §1985:XIV.2.2.4 GR4; the object-time
debugging switch; an ordinal position in the native character set). `obligations.py` counted such a row owed for ever, so
the suite's rows term could never reach zero.

A new witness kind, `implementor-only`, sits after `derivation`. A row takes it when `conformance-suite/implementor-only.json`
rules it so: the row's own citation, the quotation, the argument, and a refuter record file whose record of the row is
UPHELD. A `cases/` test accepting the edition must also name the row, to pin WiseOwl's own choice. The generator refuses an
entry missing any of these (`load_implementor_only`); `obligations.classify` refuses a ruled row with no pinning test. The
row then owes no suite test, and a NIST unit mapped to it is met (`crosswalk.MET`). The ruling is per row, and a row with
any consequence no implementor choice changes still owes the portable test of it.

The register lands empty; the PB7024 rulings fill it. Measured on this branch: `obligations.py` unchanged, at
148 of 2971 observable rows (implementor-only 0). Self-tests: obligations 12 cases (57 expectations), crosswalk 29 cases
(134), `generate.py --self-test` ALL GREEN.
