      *>--- conformance-case
      *> id: 2002-GR-13_16_30_3-3
      *> rules: [2002-GR-13.16.30.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.30.3 GR3 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTOMIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5).
       01 B PIC X(3).
       PROCEDURE DIVISION.
           MOVE "AB" TO A
           DISPLAY "[" A "]"
           MOVE "ABCDE" TO B
           DISPLAY "[" B "]"
           STOP RUN.
