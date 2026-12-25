      *>--- conformance-case
      *> id: GR-13_18_38_4-18
      *> rules: [GR-13.18.38.4-18, GR-8.5.1.9.5-p1, SR-8.10-T2.12,
      *>    2014-GR-8.5.1.6.3.4-p1, 2014-SR-8.10-T1.31]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR18 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ENT OCCURS DYNAMIC FROM 1 TO 10 INITIALIZED.
               10  ENT-A    PIC X(3).
               10  ENT-N    PIC 9(3).
       01  ENT-N-E1 PIC ZZ9.
       01  ENT-N-E2 PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO ENT-A (3)
           DISPLAY "[" ENT-A (3) "]"
           MOVE ENT-N (3) TO ENT-N-E1
           DISPLAY "[" ENT-N-E1 "]"
           DISPLAY "[" ENT-A (2) "]"
           MOVE ENT-N (2) TO ENT-N-E2
           DISPLAY "[" ENT-N-E2 "]"
           STOP RUN.
