      *>--- conformance-case
      *> id: RV-15_51_4-1
      *> rules: [RV-15.51.4-1, DOC-A.4.9-2, RV-15.51.1-p2,
      *>    RV-15.6-T21.45]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.51.4 RV1 (LOCALE-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 WS-X PIC X(5) VALUE "ABC".
       01 WS-R PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE(WS-N WS-X) TO WS-R
           DISPLAY "R1=" WS-R
           MOVE FUNCTION LOCALE-COMPARE(WS-X WS-N) TO WS-R
           DISPLAY "R2=" WS-R
           MOVE FUNCTION LOCALE-COMPARE(N"XYZ" "XYZ") TO WS-R
           DISPLAY "R3=" WS-R
           STOP RUN.
