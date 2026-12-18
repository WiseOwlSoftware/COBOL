      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-1-legal
      *> rules: [2002-SR-13.16.36.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR1 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 TIMES.
             10 CEL PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO TBL.
           DISPLAY CEL (2, 1).
           DISPLAY ENT (3).
           DISPLAY TBL.
           STOP RUN.
