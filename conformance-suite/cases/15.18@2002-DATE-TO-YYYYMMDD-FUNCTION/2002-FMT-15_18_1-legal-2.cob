      *>--- conformance-case
      *> id: 2002-FMT-15_18_1-legal-2
      *> rules: [2002-FMT-15.18.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18.1 (DATE-TO-YYYYMMDD function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2YFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(8).
       01 Y PIC 9(4).
       01 CY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION NUMVAL(FUNCTION CURRENT-DATE(1:4)) TO CY
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(850315)
           COMPUTE Y = R / 10000
           IF FUNCTION MOD(R 10000) = 315 AND Y NOT > CY + 50
              AND Y > CY - 50 AND FUNCTION MOD(Y 100) = 85
               DISPLAY "ONE ARG OK"
           ELSE
               DISPLAY "ONE ARG BAD"
           END-IF
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(850315 20)
           COMPUTE Y = R / 10000
           IF FUNCTION MOD(R 10000) = 315 AND Y NOT > CY + 20
              AND Y > CY - 80 AND FUNCTION MOD(Y 100) = 85
               DISPLAY "TWO ARG OK"
           ELSE
               DISPLAY "TWO ARG BAD"
           END-IF
           STOP RUN.
