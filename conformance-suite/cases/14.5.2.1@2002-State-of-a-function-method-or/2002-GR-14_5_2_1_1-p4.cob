      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_1-p4
      *> rules: [2002-GR-14.5.2.1.1-p4, 2014-GR-14.6.2.1.1-p4, 2002-FMT-14.1.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.1 p4 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SUBP is called twice with the check for a recursive call on.
      *> An EXIT PROGRAM that leaves SUBP active prints STILL ACTIVE at
      *> the second call; one that does nothing prints NOT REACHED.
       >>TURN EC-PROGRAM-RECURSIVE-CALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RC-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RECURSIVE-CALL.
           DISPLAY "STILL ACTIVE"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
           CALL "SUBP"
           DISPLAY "BACK 1"
           CALL "SUBP"
           DISPLAY "BACK 2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "SUB " CNT-E
           EXIT PROGRAM.
           DISPLAY "NOT REACHED".
       END PROGRAM SUBP.
       END PROGRAM MAINP.
