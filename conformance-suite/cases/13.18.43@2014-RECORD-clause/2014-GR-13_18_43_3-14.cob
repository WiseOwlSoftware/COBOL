      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-14
      *> rules: [2014-GR-13.18.43.3-14, 2002-GR-13.16.41.3-14,
      *>    GR-13.18.43.4-14, 2002-GR-13.16.41.3-7,
      *>    2014-GR-13.18.43.3-7, GR-13.18.43.4-7]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:13.18.43.3 GR14 (RECORD clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR14AEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr14aec.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
           DEPENDING ON L.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 RK PIC 9(4).
       01 L PIC 99.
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
           MOVE "ABCDEFGHIJ" TO R
           MOVE 1 TO RK
           MOVE 4 TO L
           WRITE R
           DISPLAY "W4=" ST
           MOVE 11 TO L
           WRITE R
           DISPLAY "W11=" ST
           MOVE 6 TO L
           WRITE R
           DISPLAY "W6=" ST
           CLOSE F
           OPEN I-O F
           MOVE "abcdefghij" TO R
           MOVE 4 TO L
           REWRITE R
           DISPLAY "RW4=" ST
           MOVE 11 TO L
           REWRITE R
           DISPLAY "RW11=" ST
           MOVE SPACES TO R
           READ F
           DISPLAY "R=" ST " [" R (1:6) "]"
           MOVE "abcdefghij" TO R
           MOVE 7 TO L
           REWRITE R
           DISPLAY "RW7=" ST
           CLOSE F
           STOP RUN.
