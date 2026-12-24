      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-19-3
      *> rules: [2014-GR-13.18.43.3-19]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.43.3 GR19 (RECORD clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR19BHI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "gr19bhi.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S RECORD CONTAINS 3 TO 5 CHARACTERS.
       01 R4.
          05 K PIC X.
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
           MOVE "AAAA" TO R4
           RELEASE R4
           DISPLAY "IN RANGE"
           MOVE "CCCCCC" TO R6
           RELEASE R6.
       DRAIN SECTION.
       DR-P.
           DISPLAY "DRAIN".
