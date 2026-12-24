      *>--- conformance-case
      *> id: 2014-GR-14_6_2_1_1-p1
      *> rules: [2014-GR-14.6.2.1.1-p1]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.2.1.1 p1 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-CANCEL-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D7MAIN.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "D7REC"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM D7MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D7REC RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       M-P.
           ADD 1 TO DEPTH
           IF DEPTH = 1
               CALL "D7REC"
               DISPLAY "INNER RETURNED"
               CALL "D7CAN"
           END-IF
           GOBACK.
       END PROGRAM D7REC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D7CAN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-CANCEL-ACTIVE.
       E-P.
           DISPLAY "ACTIVE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-S SECTION.
       M-P.
           CANCEL "D7REC"
           GOBACK.
       END PROGRAM D7CAN.
