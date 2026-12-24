      *>--- conformance-case
      *> id: 2014-GR-14_9_24_3-6
      *> rules: [2014-GR-14.9.24.3-6]
      *> accept: [2014]
      *> requires: [2014-A.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.3 GR6 (MOVE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE FLOAT-BINARY-32 VALUE 5.
       01 D USAGE FLOAT-BINARY-64 VALUE 5.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
           MOVE 1.0E-50 TO S. IF S = 0 DISPLAY "1=ZERO"
              ELSE DISPLAY "1=NOT".
           MOVE 1.0E-400 TO D. IF D = 0 DISPLAY "2=ZERO"
              ELSE DISPLAY "2=NOT".
           STOP RUN.
