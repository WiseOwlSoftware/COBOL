      *>--- conformance-case
      *> id: 2002-AR-15_62_2-4
      *> rules: [2002-AR-15.62.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.62.2 AR4 (RANDOM function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What seed value, and so what first returned value or
      *> sequence, does the implementor define when the first RANDOM
      *> reference in the run unit omits argument-1? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 USAGE FLOAT-LONG.
       01 R2 USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION RANDOM
           IF R1 >= 0 AND R1 < 1
               DISPLAY "FIRST IN RANGE"
           ELSE
               DISPLAY "FIRST OUT OF RANGE"
           END-IF
           COMPUTE R2 = FUNCTION RANDOM
           IF R2 >= 0 AND R2 < 1
               DISPLAY "SECOND IN RANGE"
           ELSE
               DISPLAY "SECOND OUT OF RANGE"
           END-IF
           STOP RUN.
