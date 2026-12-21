      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_121-2
      *> rules: [2002-GR-14.5.12.1.5-T14.121]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 121 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-VALIDATE-FORMAT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALFMT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-GRP.
           05  W-NUM       PIC 9(3).
       01  W-ALT REDEFINES W-GRP PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       VAL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       VAL-ERR-PARA.
           DISPLAY "FORMAT ERROR".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "ABC" TO W-ALT
           VALIDATE W-GRP
           DISPLAY "AFTER VALIDATE"
           DISPLAY W-ALT
           STOP RUN.
