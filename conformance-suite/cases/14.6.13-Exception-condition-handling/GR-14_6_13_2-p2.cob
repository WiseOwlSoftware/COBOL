      *>--- conformance-case
      *> id: GR-14_6_13_2-p2
      *> rules: [GR-14.6.13.2-p2, 2014-GR-14.6.12.2-p2,
      *>    2002-GR-14.5.12.2-p2, 2002-GR-14.5.12.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.2 (Exception condition handling). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if the content that a statement does not reference is
      *> checked: DECL then prints more than once.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(3) OCCURS 3.
       01 A PIC 9 VALUE 1.
       01 R PIC 9(3).
       01 R-E PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D1-P.
           DISPLAY "DECL".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "001XYZ003" TO G.
           MOVE T (1) TO R.
           MOVE R TO R-E.
           DISPLAY "UNSUB " R-E.
           IF A = 1 OR T (2) = 5
               DISPLAY "OR-TRUE"
           END-IF.
           IF A = 2 AND T (2) = 5
               DISPLAY "AND-TRUE"
           ELSE
               DISPLAY "AND-FALSE"
           END-IF.
           MOVE 7 TO T (2).
           MOVE "001XYZ003" TO G.
           COMPUTE T (2) = 5.
           MOVE T (2) TO R-E.
           DISPLAY "RECV " R-E.
           MOVE "001XYZ003" TO G.
           ADD 1 TO T (2).
           DISPLAY "END".
           STOP RUN.
