      *>--- conformance-case
      *> id: GR-14_7_5-p2-2
      *> rules: [GR-14.7.5-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.7.5 (Common phrases and features for statements). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2023 new-09
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       01 G.
          05 T PIC 9 OCCURS 3 VALUE 1.
       PROCEDURE DIVISION.
       M1.
           PERFORM
               ADD T (8 / Z) TO A
                   ON SIZE ERROR DISPLAY "PHRASE1"
                   NOT ON SIZE ERROR DISPLAY "NOT1"
               END-ADD
               DISPLAY "NEXT1"
           WHEN EC-SIZE
               DISPLAY "WHEN1"
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           PERFORM
               COMPUTE T (8 / Z) = 3
                   ON SIZE ERROR DISPLAY "PHRASE2"
                   NOT ON SIZE ERROR DISPLAY "NOT2"
               END-COMPUTE
               DISPLAY "NEXT2"
           WHEN EC-SIZE
               DISPLAY "WHEN2"
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           PERFORM
               MULTIPLY 8 BY T (1) T (8 / Z)
                   ON SIZE ERROR DISPLAY "PHRASE3"
                   NOT ON SIZE ERROR DISPLAY "NOT3"
               END-MULTIPLY
               DISPLAY "NEXT3"
           WHEN EC-SIZE
               DISPLAY "WHEN3"
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
