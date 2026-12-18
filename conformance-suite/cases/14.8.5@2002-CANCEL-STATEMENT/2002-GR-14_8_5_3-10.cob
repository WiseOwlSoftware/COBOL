      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-10
      *> rules: [2002-GR-14.8.5.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR10 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: When CANCEL names a program written in another
      *> language, what happens to that program's state and to a later
      *> CALL of it? The 2002 text leaves this to the implementor, so no
      *> program output follows. Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           CALL "SUBPROG"
           CANCEL "SUBPROG"
           CALL "SUBPROG"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           DISPLAY "CNT=" CNT
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
