      *>--- conformance-case
      *> id: AR-15_85_3-1
      *> rules: [AR-15.85.3-1, RV-15.6-T21.79, 2014-AR-15.79.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.3 AR1 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X1 PIC X(3) VALUE "ABC".
       01 WS-X2 PIC X(3) VALUE "ABD".
       01 WS-A1 PIC A(3) VALUE "XYZ".
       01 WS-A2 PIC A(3) VALUE "XYA".
       01 WS-R  PIC X(1).
       PROCEDURE DIVISION.
           MOVE FUNCTION STANDARD-COMPARE(WS-X1 WS-X2) TO WS-R
           DISPLAY "R1=" WS-R
           MOVE FUNCTION STANDARD-COMPARE(WS-A1 WS-A2) TO WS-R
           DISPLAY "R2=" WS-R
           MOVE FUNCTION STANDARD-COMPARE(WS-X1 WS-X1) TO WS-R
           DISPLAY "R3=" WS-R
           STOP RUN.
