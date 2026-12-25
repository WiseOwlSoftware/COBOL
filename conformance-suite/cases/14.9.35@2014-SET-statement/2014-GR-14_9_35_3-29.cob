      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-29
      *> rules: [2014-GR-14.9.35.3-29, GR-14.9.39.4-29]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR29 (SET statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR29UD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 1 TO 9.
       01 N PIC S9 VALUE -1.
       01 H PIC 9V9 VALUE 1.5.
       01 D PIC 9.
       01  D-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       B SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       B-P.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET CAP TO 4
           SET CAP UP BY N
           MOVE CAP TO D
           MOVE D TO D-E
           DISPLAY "UP-NEG=" D-E
           SET CAP UP BY H
           MOVE CAP TO D
           MOVE D TO D-E
           DISPLAY "UP-FRAC=" D-E
           SET CAP DOWN BY N
           MOVE CAP TO D
           MOVE D TO D-E
           DISPLAY "DOWN-NEG=" D-E
           SET CAP DOWN BY H
           MOVE CAP TO D
           MOVE D TO D-E
           DISPLAY "DOWN-FRAC=" D-E
           STOP RUN.
