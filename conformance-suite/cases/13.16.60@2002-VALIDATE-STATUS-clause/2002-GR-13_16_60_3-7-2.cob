      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-7-2
      *> rules: [2002-GR-13.16.60.3-7, 2014-GR-13.18.62.3-7]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR7 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR7INIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC X.
       01 REC.
          05 FLD-A PIC 9(3) PRESENT WHEN FLAG = "Y".
          05 FLD-B PIC 9(3).
       01 STAT-A PIC X
          VALIDATE-STATUS IS "E" WHEN ERROR FOR FLD-A
          VALIDATE-STATUS IS "V" WHEN NO ERROR FOR FLD-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "N" TO FLAG
           MOVE "ABC123" TO REC
           MOVE "?" TO STAT-A
           VALIDATE REC
           DISPLAY "A=[" STAT-A "]"
           MOVE "Y" TO FLAG
           MOVE "ABC123" TO REC
           VALIDATE REC
           DISPLAY "A=[" STAT-A "]"
           STOP RUN.
