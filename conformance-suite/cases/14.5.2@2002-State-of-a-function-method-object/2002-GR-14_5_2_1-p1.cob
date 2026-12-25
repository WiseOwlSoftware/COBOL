      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1-p1
      *> rules: [2002-GR-14.5.2.1-p1, 2014-GR-14.6.2.1.2.1-p1,
      *>    2014-GR-14.6.2.1-p1, 2002-GR-14.5.2.1.2.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1 p1 (State of a function, method, object, or
      *> program). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the review
      *> pass of the suite-2002 stage 1 (kb/Work PB7257), its verdict on
      *> the earlier test WRONG: Activated program 'may also be initial
      *> or last-used'. Expected lines are right, but DISPLAY CNT shows
      *> an unedited numeric item, which the portability rules forbid;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBLAST"
           CALL "SUBLAST"
           CALL "SUBINIT"
           CALL "SUBINIT"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLAST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01 CNT-ED PIC Z9.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-ED
           DISPLAY "LAST" CNT-ED
           EXIT PROGRAM.
       END PROGRAM SUBLAST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBINIT IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01 CNT-ED PIC Z9.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-ED
           DISPLAY "INIT" CNT-ED
           EXIT PROGRAM.
       END PROGRAM SUBINIT.
