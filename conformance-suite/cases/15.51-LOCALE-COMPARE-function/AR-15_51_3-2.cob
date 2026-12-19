      *>--- conformance-case
      *> id: AR-15_51_3-2
      *> rules: [AR-15.51.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.51.3 AR2 (LOCALE-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * LOCALE-COMPARE WITH ARGUMENT-2 OF PERMITTED CLASSES
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMPARG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X1        PIC X(5) VALUE "HELLO".
       01  WS-X2        PIC X(5) VALUE "HELLO".
       01  WS-A1        PIC A(5) VALUE "WORLD".
       01  WS-A2        PIC A(5) VALUE "WORLD".
       01  WS-R         PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-COMPARE (WS-X1, WS-X2) TO WS-R
           DISPLAY "X:" WS-R
           MOVE FUNCTION LOCALE-COMPARE (WS-A1, WS-A2) TO WS-R
           DISPLAY "A:" WS-R
           STOP RUN.
