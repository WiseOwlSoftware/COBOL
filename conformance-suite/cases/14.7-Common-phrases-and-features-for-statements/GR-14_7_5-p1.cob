      *>--- conformance-case
      *> id: GR-14_7_5-p1
      *> rules: [GR-14.7.5-p1, GR-14.7.5-p2]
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
       PROGRAM-ID. WHN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 A-E PIC Z.
       01 Z PIC 9 VALUE 0.
       01 G.
          05 T PIC 9 OCCURS 3 VALUE 1.
       01 I PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       M1.
           PERFORM
               ADD 5 TO A
               DISPLAY "NOT-REACHED-OK"
           WHEN EC-SIZE
               DISPLAY "WHEN1 " FUNCTION TRIM(
                   FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           MOVE A TO A-E.
           DISPLAY "A=" A-E.
           PERFORM
               ADD 5 TO A ON SIZE ERROR DISPLAY "PHRASE" END-ADD
           WHEN EC-SIZE
               DISPLAY "WHEN2"
           END-PERFORM.
           MOVE A TO A-E.
           DISPLAY "A=" A-E.
           PERFORM
               IF (A / Z) = 1 DISPLAY "T" ELSE DISPLAY "F" END-IF
           WHEN EC-SIZE
               DISPLAY "WHEN3 " FUNCTION TRIM(
                   FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
