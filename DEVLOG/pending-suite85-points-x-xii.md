## 1985 suite: the report-file FD's VARYING forms, and why 42 points of X, XI and XII are written by no program

PB7033 owed 54 format points in X, XI and XII (X.4.3.2 37, X.4.2.2 12, XII.2.2 3, X.2.3.1 2). Measured with the harness's own
catalog and record, not from the note.

**Written.** `pb7199_report_fd_varying_85` writes the seven spellings of `RECORD IS VARYING IN SIZE [[FROM n] [TO m]
CHARACTERS] [DEPENDING ON d]` in the FD of a report file (§1985:X.4.2.2 format 3): every optional word, none, FROM and TO without
CHARACTERS, FROM alone, the integer alone before TO, the bracket and DEPENDING left out. The expected output is the status 00
of OPEN OUTPUT and CLOSE (§1985:VII.1.3.5 GRL2.1a); the report writer's record is the implementor's (§1985:XIII.3.2.4 GR2). 12
points credited (PB7033's slice 54 to 42; the status line's points 326 to 314). WiseOwl passes the test in-process and
GnuCOBOL 3.2.0 passes it.

**Not written, with the reason.**
- X.4.3.2 format 1, 37 points, every one inside the OCCURS bracket. The page prints (PDF page 536) both OCCURS forms in one bracket
  with no brace, in an entry whose level-number is 01. No program writes it: §1985:VI.5.8.3 SR1 forbids OCCURS in an entry with
  level-number 01, and the bracket would need two OCCURS clauses in one entry. An OCCURS entry at level 05 credits none (the
  matcher takes the format's `01` as a word).
- XII.2.2, 3 points (OF, IN, OF with IN written). Where library-name-1's text lies is the implementor's (§1985:XII.2.3 SR1 leaves
  the library to the implementation); the suite allows the library folder only in a WiseOwl test (design §3, kb/Work PB5453), and
  WiseOwl reads the name as a folder (CBL3620 when the text is beside the program).
- X.2.3.1, 2 points (`source-program` written and repeated). A reading gap, not a missing program: the grammar parses a contained
  program as `nestedProgram`, which is not in `coverage.OPERAND_RULES`, so a program with contained programs yields inlined
  `identificationDivision procedureDivision ...` tokens and never the `programUnit` token the format's operand takes.
