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
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBA"
           CALL "SUBA"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY "SUBA " CNT
           EXIT PROGRAM.
       END PROGRAM SUBA.
       END PROGRAM MAINP.
