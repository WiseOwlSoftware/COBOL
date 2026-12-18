      *>--- conformance-case
      *> id: 2002-GR-B_3-p1
      *> rules: [2002-GR-B.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.3 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           DISPLAY "TRANSLATED AND EXECUTED"
           CALL "SUBPROG"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
           DISPLAY "RUN UNIT OF TWO PROGRAMS"
           GOBACK.
       END PROGRAM SUBPROG.
