      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-4
      *> rules: [2002-GR-13.16.36.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR4 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E PIC X OCCURS 3 TIMES.
       01 W PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           MOVE W TO T.
           DISPLAY T.
           DISPLAY E(3).
           STOP RUN.
