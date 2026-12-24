      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_7-2
      *> rules: [2002-GR-14.5.12.1.5-T14.7, 2014-GR-14.6.12.1.5-T14.7]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 7 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 T-GROUP.
          05 T-ELEM PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       01 W-X PIC X(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ODO-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       ODO-ERR-P.
           DISPLAY "ODO CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "START".
           MOVE 5 TO N.
           MOVE T-GROUP TO W-X.
           DISPLAY "NOT TERMINATED".
           STOP RUN.
