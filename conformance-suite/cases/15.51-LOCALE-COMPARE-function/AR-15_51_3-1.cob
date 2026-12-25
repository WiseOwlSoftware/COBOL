      *>--- conformance-case
      *> id: AR-15_51_3-1
      *> rules: [AR-15.51.3-1, 2014-AR-15.47.2-1, 2014-RV-15.6-T22.41]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.51.3 AR1 (LOCALE-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMPTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA   PIC A(5) VALUE "HELLO".
       01 WS-ALNUM   PIC X(5) VALUE "WORLD".
       01 WS-RESULT  PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-COMPARE (WS-ALPHA "HELLO")
             TO WS-RESULT
           DISPLAY "A:" WS-RESULT
           MOVE FUNCTION LOCALE-COMPARE (WS-ALNUM WS-ALNUM)
             TO WS-RESULT
           DISPLAY "X:" WS-RESULT
           STOP RUN.
