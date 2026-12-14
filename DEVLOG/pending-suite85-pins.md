## The COBOL-85 suite pins two more implementor-only rows, withdraws a non-portable witness and replaces part of it

kb/Work PB7146, PB7142 and PB7148. Account 2, 1985 content.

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

`implementor-only.json` grows from 26 rows to 31. The PB7142 addendum lists about a dozen more cleared tests that write a
WiseOwl implementor-name; each one still needs its own judgment.

**A measuring defect filed (PB7148).** A points record's freshness key leaves out `formats.py`, `crosswalk.py` and the
compiler's parse-tree dump, so `coverage.py --check` read CURRENT after the matcher merged, and the PB7024 landing kept 36
records of the old reading. Integration 2 re-records them, and the fix is built after it lands.

**A count corrected.** The PB7024 entry gave `generate.py --check` as GREEN over 12225 tests. Its merged tree held 12232.
