      *>--- conformance-case
      *> id: GR-14_7_5-p2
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
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       01 G.
          05 T PIC 9 OCCURS 3 VALUE 1.
       01 I PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D1-P.
           DISPLAY "DECL-SUB".
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D2-P.
           DISPLAY "DECL-SIZE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           ADD 1 TO T (I)
               ON SIZE ERROR DISPLAY "PHRASE"
           END-ADD.
           DISPLAY "A1".
           COMPUTE A = T (8 / Z)
               ON SIZE ERROR DISPLAY "PHRASE2"
           END-COMPUTE.
           DISPLAY "A2".
           DIVIDE A BY Z GIVING A
               ON SIZE ERROR DISPLAY "PHRASE3"
           END-DIVIDE.
           DISPLAY "A3".
           STOP RUN.
