      *>--- conformance-case
      *> id: 2002-GR-14_5_12_2-1-2
      *> rules: [2002-GR-14.5.12.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.2 GR1 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2002 14.5.12.2 GR1: a class test of invalid numeric data raises
      *> nothing; ADD referencing the same invalid sending operand sets
      *> EC-DATA-INCOMPATIBLE (fatal: declarative runs, run unit ends).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECDATA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-GROUP.
          05 W-NUM PIC 9(3).
       01 K PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DI-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       DI-PARA.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "ABC" TO W-GROUP
           IF W-NUM IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF
           ADD W-NUM TO K
           DISPLAY "NOT REACHED"
           STOP RUN.
