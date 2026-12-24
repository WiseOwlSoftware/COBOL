      *>--- conformance-case
      *> id: AR-15_85_3-3
      *> rules: [AR-15.85.3-3, 2014-AR-15.79.2-3]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.3 AR3 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ALPHA     PIC A(3) VALUE "ABC".
       01  WS-ALNUM     PIC X(3) VALUE "ABC".
       01  WS-ALNUM2    PIC X(3) VALUE "ABD".
       01  WS-RESULT    PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION STANDARD-COMPARE (WS-ALPHA WS-ALNUM)
             TO WS-RESULT
           DISPLAY "R1=" WS-RESULT
           MOVE FUNCTION STANDARD-COMPARE (WS-ALPHA WS-ALNUM2)
             TO WS-RESULT
           DISPLAY "R2=" WS-RESULT
           STOP RUN.
