      *>--- conformance-case
      *> id: 2002-FMT-15_62_1
      *> rules: [2002-FMT-15.62.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.62.1 (RANDOM function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC S99V9(9).
       01 R2 PIC S99V9(9).
       01 R3 PIC S99V9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION RANDOM (5)
           IF R1 >= 0 AND R1 < 1
               DISPLAY "ARG OK"
           ELSE
               DISPLAY "ARG BAD"
           END-IF
           COMPUTE R2 = FUNCTION RANDOM ()
           IF R2 >= 0 AND R2 < 1
               DISPLAY "EMPTY OK"
           ELSE
               DISPLAY "EMPTY BAD"
           END-IF
           COMPUTE R3 = FUNCTION RANDOM
           IF R3 >= 0 AND R3 < 1
               DISPLAY "BARE OK"
           ELSE
               DISPLAY "BARE BAD"
           END-IF
           STOP RUN.
