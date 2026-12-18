      *>--- conformance-case
      *> id: 2002-GR-9_1_12_7-1
      *> rules: [2002-GR-9.1.12.7-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.7 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOST51.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               LOCK MODE IS MANUAL
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "LOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               LOCK MODE IS MANUAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  K1 PIC 9(4).
       01  K2 PIC 9(4).
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       E1-P.
           CONTINUE.
       E2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       E2-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT F1
           MOVE 1 TO K1
           MOVE "RECORD-ONE" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F1
           OPEN I-O SHARING WITH ALL OTHER F2
           MOVE 1 TO K1
           READ F1 WITH LOCK
           DISPLAY "S1=" S1
           MOVE 1 TO K2
           READ F2 WITH LOCK
           DISPLAY "S2=" S2
           UNLOCK F1
           MOVE 1 TO K2
           READ F2 WITH LOCK
           DISPLAY "S2=" S2
           CLOSE F2
           CLOSE F1
           STOP RUN.
