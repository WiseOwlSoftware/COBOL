      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2-p1
      *> rules: [2002-GR-14.5.2.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.2 p1 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: When a function, method, or program is activated,
      *> the data within is in either the initial state or the last-used
      *> state; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBA"
           CALL "SUBA"
           CALL "SUBB"
           CALL "SUBB"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 5.
       01 OUT-X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
           MOVE CNT TO OUT-X
           DISPLAY "SUBA " OUT-X
           ADD 1 TO CNT
           EXIT PROGRAM.
       END PROGRAM SUBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBB IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 5.
       01 OUT-X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
           MOVE CNT TO OUT-X
           DISPLAY "SUBB " OUT-X
           ADD 1 TO CNT
           EXIT PROGRAM.
       END PROGRAM SUBB.
       END PROGRAM MAINP.
