      *>--- conformance-case
      *> id: 2014-GR-14_9_4_3-3
      *> rules: [2014-GR-14.9.4.3-3, 2014-FMT-13.18.19.1]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.3 GR3 (CALL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X DYNAMIC LENGTH LIMIT 8.
       PROCEDURE DIVISION.
           MOVE "" TO N
           CALL N
              ON EXCEPTION DISPLAY "EXC " FUNCTION EXCEPTION-STATUS
              NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           STOP RUN.
