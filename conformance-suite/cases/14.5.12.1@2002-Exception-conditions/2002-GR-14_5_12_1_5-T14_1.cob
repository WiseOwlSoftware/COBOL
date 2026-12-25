      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_1
      *> rules: [2002-GR-14.5.12.1.5-T14.1, 2014-GR-14.6.12.1-p5,
      *>    2014-GR-14.6.12.1.5-T14.1, 2002-GR-14.5.12.1-p5]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 1 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECALL.
       >>TURN EC-ALL CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB.
           05  T PIC 9 OCCURS 3 TIMES.
       01  I PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       ERR-P.
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 5 TO I
           MOVE 1 TO T (I)
           DISPLAY "DONE"
           STOP RUN.
