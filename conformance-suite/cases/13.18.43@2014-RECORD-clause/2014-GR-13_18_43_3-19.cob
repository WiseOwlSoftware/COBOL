      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-19
      *> rules: [2014-GR-13.18.43.3-19, 2002-GR-13.16.41.3-19,
      *>    GR-13.18.43.4-19]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:13.18.43.3 GR19 (RECORD clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR19AEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr19aec.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD CONTAINS 3 TO 5 CHARACTERS.
       01 R2 PIC X(2).
       01 R4 PIC X(4).
       01 R6 PIC X(6).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
       D-P.
           DISPLAY "EC " FUNCTION EXCEPTION-STATUS (1:18) " " ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE 1 TO RK
           MOVE "22" TO R2
           WRITE R2
           DISPLAY "W2=" ST
           MOVE "666666" TO R6
           WRITE R6
           DISPLAY "W6=" ST
           MOVE "4444" TO R4
           WRITE R4
           DISPLAY "W4=" ST
           CLOSE F
           OPEN I-O F
           MOVE "zz" TO R2
           REWRITE R2
           DISPLAY "RW2=" ST
           MOVE "zzzzzz" TO R6
           REWRITE R6
           DISPLAY "RW6=" ST
           MOVE SPACES TO R4
           READ F
           DISPLAY "R=" ST " [" R4 "]"
           MOVE "5555" TO R4
           REWRITE R4
           DISPLAY "RW4=" ST
           CLOSE F
           STOP RUN.
