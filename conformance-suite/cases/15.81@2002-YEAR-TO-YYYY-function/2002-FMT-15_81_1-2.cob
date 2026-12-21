      *>--- conformance-case
      *> id: 2002-FMT-15_81_1-2
      *> rules: [2002-FMT-15.81.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.81.1 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2002 15.81.1: argument-2 and argument-3 are optional; omitted
      *> argument-2 is 50 (15.81.2 GR3), omitted argument-3 is the year
      *> of execution (15.81.2 GR5). Date-independent comparisons.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTYFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC 9(4).
       01 A2 PIC 9(4).
       01 A3 PIC 9(4).
       01 CUR PIC 9(4).
       01 R PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE CUR = FUNCTION NUMVAL(FUNCTION CURRENT-DATE(1:4))
           COMPUTE A3 = FUNCTION YEAR-TO-YYYY(4 23 1995)
           MOVE A3 TO R
           DISPLAY R
           COMPUTE A2 = FUNCTION YEAR-TO-YYYY(4 23)
           COMPUTE A3 = FUNCTION YEAR-TO-YYYY(4 23 CUR)
           IF A2 = A3 DISPLAY "TWO ARGS SAME" ELSE DISPLAY "TWO DIFF"
           END-IF
           COMPUTE A1 = FUNCTION YEAR-TO-YYYY(4)
           COMPUTE A3 = FUNCTION YEAR-TO-YYYY(4 50 CUR)
           IF A1 = A3 DISPLAY "ONE ARG SAME" ELSE DISPLAY "ONE DIFF"
           END-IF
           COMPUTE A1 = FUNCTION YEAR-TO-YYYY(98 -15 2008)
           MOVE A1 TO R
           DISPLAY R
           STOP RUN.
