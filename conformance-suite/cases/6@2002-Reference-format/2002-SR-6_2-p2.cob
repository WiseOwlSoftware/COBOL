      *>--- conformance-case
      *> id: 2002-SR-6_2-p2
      *> rules: [2002-SR-6.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p2 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MARGINL.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
STOP. *    DISPLAY "WRONG: COMMENT LINE EXECUTED".
DISPLA     DISPLAY "MARGIN L OK".
000700     STOP RUN.
