      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_10-2
      *> rules: [2002-GR-14.5.12.1.5-T14.10, 2014-GR-14.6.12.1.5-T14.12]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 10 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNDFAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BAD-SUB-PARA.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           MOVE "A" TO ELT (IX)
           DISPLAY "NOT REACHED"
           STOP RUN.
