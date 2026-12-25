      *>--- conformance-case
      *> id: RV-15_85_4-3
      *> rules: [RV-15.85.4-3, RV-15.6-T21.79, RV-15.85.1-p2,
      *>    2014-AR-15.79.2-3, 2014-RV-15.79.3-3,
      *>    AR-15.85.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.4 RV3 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-N PIC N(3) VALUE N"ABC".
       01 WS-M PIC N(3) VALUE N"ABD".
       01 WS-R PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION STANDARD-COMPARE(WS-A WS-N) TO WS-R
           DISPLAY "R1=" WS-R
           MOVE FUNCTION STANDARD-COMPARE(WS-A WS-M) TO WS-R
           DISPLAY "R2=" WS-R
           STOP RUN.
