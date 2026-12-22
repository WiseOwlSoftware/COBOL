      *>--- conformance-case
      *> id: 2014-FMT-14_9_25_1-2
      *> rules: [2014-FMT-14.9.25.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.25.1 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF080.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9 VALUE 2.3.
       01 B PIC 9V9 VALUE 2.3.
       01 E1 PIC 9.9.
       01 E2 PIC 9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MULTIPLY 1.5 BY A B ROUNDED
           MOVE A TO E1
           MOVE B TO E2
           DISPLAY E1 " " E2
           STOP RUN.
