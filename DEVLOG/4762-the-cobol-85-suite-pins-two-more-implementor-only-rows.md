## Entry 4762 — 2026-12-14 09:45 PST — The COBOL-85 suite pins two more implementor-only rows, withdraws a non-portable witness and replaces part of it

kb/Work PB7146, PB7142, PB7150 and PB7151. Account 2, 1985 content.

**Two rows pinned (PB7146).** WiseOwl's choice for two of the five unpinned implementor-only rows is now pinned by a test
in the `wiseowl/` tree:
- `w85_pb7146_pin_date_compiled_listing` reads its own listing and shows that the DATE-COMPILED paragraph prints the
  compile instant in place of the written comment-entry (DOC-A.1-117).
- `w85_pb7146_pin_stop_run_purges_messages` runs a server run unit that partly receives a message and leaves a SEND
  portion with no EMI before STOP RUN. It then shows both are gone (docs/conformance/3.3).

Each pin has a control run that fails when the behaviour changes.

**A witness withdrawn (PB7142).** The cleared `w85_pb292_record_delimiter_witness` writes `RECORD DELIMITER IS
BINARY-SEQUENTIAL` (WiseOwl's implementor-name) and STANDARD-1 (a tape element), so it is not portable. It is now
`portable: unverified`, and its status reading and GnuCOBOL baseline entry are re-recorded away. A refuter ruled the four
rows it witnessed:
- FMT-VII.2.8.2, GR-VII.2.8.4-2 and -5 are implementor-only, and the withdrawn test pins them.
- GR-VII.2.8.4-4 is not. With no clause, the lengths written are the lengths read under any method (GR1, VII.3.8.4 GR11).
  The new portable test `w85_pb7142_rd_absent_lengths_read_back` shows it on WiseOwl and on GnuCOBOL.

`implementor-only.json` grows from 26 rows to 31. The PB7142 addendum judges 12 more cleared tests that write a WiseOwl
implementor-name: none is portable, and it lists the repair or ruling for each.

**A computer-name is the implementor's (PB7150, PB7151).** 292 cleared 85 tests write a computer-name. In 1985, PROGRAM
COLLATING SEQUENCE, SEGMENT-LIMIT and WITH DEBUGGING MODE can be written only after one (printed pages V-3 and VI-11), and
a refuter found that a conforming 1985 implementation may refuse a computer-name it does not define. The decision: the
suite writes one placeholder computer-name, and the harness replaces it with each compiler's declared name, as the NIST
CCVS X-cards do. It is built in a later change.

**A count corrected.** The PB7024 entry gave `generate.py --check` as GREEN over 12225 tests. Its merged tree held 12232.

