      *>--- conformance-case
      *> id: 2014-GR-9_1_13-p3
      *> rules: [2014-GR-9.1.13-p3]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.1.13 p3 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r30 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PP3E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "p3e.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K0 FILE STATUS IS S0
               .
           SELECT B ASSIGN TO "p3e.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K1 FILE STATUS IS S1
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT C ASSIGN TO "p3e.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K2 FILE STATUS IS S2
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 RA PIC X(4).
       FD B.
       01 RB PIC X(4).
       FD C.
       01 RC PIC X(4).
       WORKING-STORAGE SECTION.
       01 S0 PIC XX.
       01 K0 PIC 9(4).
       01 S1 PIC XX.
       01 K1 PIC 9(4).
       01 S2 PIC XX.
       01 K2 PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-RECORD-OPERATION.
       D1P.
           DISPLAY "USE " S2.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT A
           MOVE 1 TO K0
           MOVE "ONE" TO RA
           WRITE RA
           CLOSE A
           OPEN I-O B
           OPEN I-O C
           MOVE 1 TO K1
           READ B WITH LOCK
           MOVE 1 TO K2
           READ C
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "NOT-INVALID"
           END-READ
           DISPLAY "AFTER " S2
           UNLOCK B
           MOVE 1 TO K2
           READ C
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "NOT-INVALID"
           END-READ
           DISPLAY "AFTER " S2
           CLOSE B
           CLOSE C
           STOP RUN.
