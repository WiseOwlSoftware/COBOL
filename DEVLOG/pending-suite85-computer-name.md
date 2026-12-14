## The suite's computer-name becomes a per-compiler placeholder, and the COBOL-85 suite sheds every system-name a conforming compiler need not define

kb/Work PB7151, PB7142, PB7146 and PB7148. Account 2, 1985 content.

**A computer-name is the implementor's (PB7151).** "Computer-name is a system-name; thus the formation of a
computer-name is defined by the implementor" (§1985:C.2 item 8). So a conforming 1985 compiler may refuse any
computer-name it does not define, and 292 cleared tests wrote their own. The suite now does what the NIST CCVS does with
its X-cards. A portable test writes the placeholder `SUITE-COMPUTER`, each adapter declares the computer-name its
compiler accepts (`computer-name`), and both runners write that name over the placeholder in the staged source. Both
WiseOwl and GnuCOBOL declare the placeholder itself, so for them nothing changes on disk. `run.py` uses
`cobol_source.substitute_computer_name`; the in-process runner uses `SuiteComputerName.Substitute`. One fixture holds the
two to the same answers, and the runner-drift replay compares the staged source's hash for every test. The 292 tests were
rewritten in place. GnuCOBOL 3.2.0 gives every one of them the verdict it gave before.

**A lint for every system-name.** `cobol_source.system_name_issues` refuses, at every edition a test is accepted at, any
other computer-name, a SPECIAL-NAMES implementor-name entry (a switch, a device, a feature), an ALPHABET implementor code
and a RECORD DELIMITER implementor-name or STANDARD-1. It found 33 tests whose subject needs one. They are withdrawn with
a checked reason: 13 external-switch tests, 3 RERUN tests, 4 device or feature mnemonics, 6 RECORD DELIMITER tests and 7
tests about the spelling of a computer-name. Fifteen tests carried one only incidentally and are repaired: the switch,
SYSOUT, TOP-FORM or STANDARD-1 is gone, and so are the output lines and the rows it alone carried. The PB7151 addendum
lists each one.

**The cost is visible, not hidden.** 28 rows lost their last portable witness. `suite_status.py --edition 85` moved from
rows 5 · points 294 · NIST 208 to rows 33 · points 326 · NIST 332. The suite had been counting those rows on tests
no second compiler is bound to accept. Each one now owes a portable test or, where only an implementor-name can show it, a per-row implementor-only
ruling.

**One addendum repair was not portable.** PB7142 proposed no-clause copies of two LINE-SEQUENTIAL tests. The LINAGE copy
is `w85_pb7142_rd_absent_linage_counter`. GnuCOBOL fails it: its LINAGE-COUNTER is not "an unsigned integer whose size is
equal to the size of integer-1" (§1985:VII.1.3.7 p1). The length-conflict copy was not written. It reads a file under
record sizes other than the ones it was written with, and "The implementor defines which of the fixed file attributes are
validated during the execution of the OPEN statement" (§1985:VII.4.3.4 GR8). GnuCOBOL's OPEN returns 39 there.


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
