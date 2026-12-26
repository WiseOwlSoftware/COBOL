      *>--- conformance-case
      *> id: SR-13_18_44_3-1
      *> rules: [SR-13.18.44.3-1, 2014-SR-13.18.44.2-1,
      *>    2014-GR-13.18.44.3-1, GR-13.18.44.4-1,
      *>    2002-GR-13.16.42.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR1 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A            PIC X(4) VALUE "ABCD".
           05  B REDEFINES A PIC X(2).
           05  REDEFINES A  PIC X(3).
           05  N            PIC 9(4) VALUE 1234.
           05  X REDEFINES N PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY B
           DISPLAY X
           MOVE "WXYZ" TO A
           DISPLAY B
           STOP RUN.
