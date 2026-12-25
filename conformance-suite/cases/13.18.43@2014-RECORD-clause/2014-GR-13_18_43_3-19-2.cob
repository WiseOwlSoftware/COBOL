      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-19-2
      *> rules: [2014-GR-13.18.43.3-19, 2002-GR-13.16.41.3-19,
      *>    GR-13.18.43.4-19]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:13.18.43.3 GR19 (RECORD clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR19BLO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "gr19blo.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S RECORD CONTAINS 3 TO 5 CHARACTERS.
       01 R4.
          05 K PIC 9.
          05 FILLER PIC X(3).
       01 R2 PIC X(2).
       01 R6 PIC X(6).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       D-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS (1:21)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT S ON ASCENDING KEY K
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS DRAIN
           DISPLAY "END"
           STOP RUN.
       FEED SECTION.
       F-P.
           MOVE "1AAA" TO R4
           RELEASE R4
           DISPLAY "IN RANGE"
           MOVE "BB" TO R2
           RELEASE R2.
       DRAIN SECTION.
       DR-P.
           DISPLAY "DRAIN".
