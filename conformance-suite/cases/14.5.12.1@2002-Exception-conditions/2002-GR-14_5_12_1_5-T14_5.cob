      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_5
      *> rules: [2002-GR-14.5.12.1.5-T14.5, 2014-GR-14.6.12.1.5-T14.5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 5 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECBND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 4.
       01 W PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND.
       BND-P.
           DISPLAY "BOUND"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE ELT (IX) TO W
           DISPLAY "NOT RAISED"
           STOP RUN.
