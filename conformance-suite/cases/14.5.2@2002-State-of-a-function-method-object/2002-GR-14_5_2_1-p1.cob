      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1-p1
      *> rules: [2002-GR-14.5.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1 p1 (State of a function, method, object, or
      *> program). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           DISPLAY "LAST " CNT
           EXIT PROGRAM.
       END PROGRAM SUBLAST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBINIT IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           DISPLAY "INIT " CNT
           EXIT PROGRAM.
       END PROGRAM SUBINIT.
