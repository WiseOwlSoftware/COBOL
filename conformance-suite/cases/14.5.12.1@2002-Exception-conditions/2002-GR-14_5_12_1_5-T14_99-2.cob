      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_99-2
      *> rules: [2002-GR-14.5.12.1.5-T14.99,
      *>    2014-GR-14.6.12.1.5-T14.110, 2002-GR-14.6.4-5]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 99 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2002 SET format 9 GR16: a non-integer arithmetic-expression-3
      *> raises EC-SIZE-ADDRESS (fatal): declarative runs, then run unit ends.
       >>TURN EC-SIZE-ADDRESS CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "AAAABBBB".
          05 T PIC X(4) OCCURS 2 TIMES.
       01 P1 USAGE POINTER.
       01 H PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ADDRESS.
       D-PARA.
           DISPLAY "RAISED".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF T(1)
           SET P1 UP BY 4
           DISPLAY "INTEGER OK"
           SET P1 UP BY H
           DISPLAY "NOT REACHED"
           STOP RUN.
