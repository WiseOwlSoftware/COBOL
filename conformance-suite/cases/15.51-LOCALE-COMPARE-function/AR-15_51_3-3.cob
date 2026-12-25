      *>--- conformance-case
      *> id: AR-15_51_3-3
      *> rules: [AR-15.51.3-3, RV-15.6-T21.45, 2014-AR-15.47.2-3,
      *>    2002-AR-15.40.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.51.3 AR3 (LOCALE-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMPCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA     PIC A(5) VALUE "HELLO".
       01 WS-ALNUM     PIC X(5) VALUE "HELLO".
       01 WS-RESULT    PIC X(1).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE (WS-ALPHA WS-ALNUM)
               TO WS-RESULT
           DISPLAY "R1=" WS-RESULT
           MOVE FUNCTION LOCALE-COMPARE (WS-ALNUM WS-ALPHA)
               TO WS-RESULT
           DISPLAY "R2=" WS-RESULT
           STOP RUN.
