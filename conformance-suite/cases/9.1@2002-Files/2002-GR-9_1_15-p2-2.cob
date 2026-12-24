      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p2-2
      *> rules: [2002-GR-9.1.15-p2, 2014-GR-14.9.29.3-11,
      *>    2014-GR-9.1.15-p1, 2014-GR-9.1.15-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2002-B.3-28, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.15 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUTOREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "AUTRDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS.
           SELECT AS1 ASSIGN TO "AUTRDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS S1.
           SELECT AM1 ASSIGN TO "AUTRDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS S2.
           SELECT BF ASSIGN TO "AUTRDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K3
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       FD  AS1.
       01  R1 PIC X(4).
       FD  AM1.
       01  R2 PIC X(4).
       FD  BF.
       01  R3 PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS PIC XX.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  K1 PIC 9(4).
       01  K2 PIC 9(4).
       01  K3 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WF
           MOVE "ONE " TO WR
           WRITE WR
           CLOSE WF
      *> single: the next I-O statement releases the lock
           OPEN INPUT AS1
           OPEN INPUT BF
           MOVE 1 TO K1
           READ AS1
           DISPLAY "SINGLE A1 " S1
           MOVE 1 TO K3
           READ BF
           DISPLAY "SINGLE B-HELD " S3
           MOVE 9 TO K1
           READ AS1
           DISPLAY "SINGLE A9 " S1
           MOVE 1 TO K3
           READ BF
           DISPLAY "SINGLE B-AFTER " S3
           CLOSE AS1
           CLOSE BF
      *> multiple: only UNLOCK releases
           OPEN INPUT AM1
           OPEN INPUT BF
           MOVE 1 TO K2
           READ AM1
           DISPLAY "MULTI A1 " S2
           MOVE 9 TO K2
           READ AM1
           DISPLAY "MULTI A9 " S2
           MOVE 1 TO K3
           READ BF
           DISPLAY "MULTI B-HELD " S3
           UNLOCK AM1 RECORDS
           MOVE 1 TO K3
           READ BF
           DISPLAY "MULTI B-AFTER-UNLOCK " S3
           CLOSE AM1
           CLOSE BF
           STOP RUN.
