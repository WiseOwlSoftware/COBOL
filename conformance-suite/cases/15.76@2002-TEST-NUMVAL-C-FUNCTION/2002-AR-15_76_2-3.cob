      *>--- conformance-case
      *> id: 2002-AR-15_76_2-3
      *> rules: [2002-AR-15.76.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.76.2 AR3 (TEST-NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVCLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS "POSIX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC S9(4) VALUE 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION TEST-NUMVAL-C ("123" LOCALE LOC-1)
             TO WS-R
           IF WS-R = 0
               DISPLAY "VALID 123"
           ELSE
               DISPLAY "INVALID 123"
           END-IF
           MOVE FUNCTION TEST-NUMVAL-C ("1X3" LOCALE LOC-1)
             TO WS-R
           IF WS-R = 0
               DISPLAY "VALID 1X3"
           ELSE
               DISPLAY "INVALID 1X3"
           END-IF
           STOP RUN.
