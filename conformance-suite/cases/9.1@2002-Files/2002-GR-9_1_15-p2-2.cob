      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p2-2
      *> rules: [2002-GR-9.1.15-p2, 2014-GR-14.9.29.3-11,
      *>    2014-GR-9.1.15-p1, 2014-GR-9.1.15-p2, GR-9.1.16-p1,
      *>    GR-9.1.16-p2, 2002-GR-9.1.15-p1, 2002-GR-14.8.29.3-10,
      *>    GR-14.9.30.4-11]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:9.1.15 p2: "For automatic single-record locking, the
      *> runtime system controls the setting and releasing of locks.
      *> For automatic multiple-record locking, the runtime system
      *> controls the setting of locks, and the application controls
      *> the releasing of locks by the execution of an explicit UNLOCK
      *> statement." A second file connector finds out whether the lock
      *> exists. With single locking the lock of record 1 is gone after
      *> the next READ of the holder; with multiple locking it is still
      *> there, and the UNLOCK statement releases it. In the last part
      *> the holder reads the records 1 and 2 with multiple locking,
      *> and has both locked until the UNLOCK. A compiler that sets no
      *> lock on an automatic READ, that keeps a single lock after the
      *> next READ, that releases a multiple lock before the UNLOCK, or
      *> that has one lock at a time with multiple locking, prints
      *> another line.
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
           MOVE "TWO " TO WR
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
           CLOSE BF
      *> multiple: both records read are locked
           OPEN INPUT BF
           MOVE 1 TO K2
           READ AM1
           MOVE 2 TO K2
           READ AM1
           DISPLAY "BOTH A2 " S2
           MOVE 1 TO K3
           READ BF
           DISPLAY "BOTH B1-HELD " S3
           MOVE 2 TO K3
           READ BF
           DISPLAY "BOTH B2-HELD " S3
           UNLOCK AM1 RECORDS
           MOVE 1 TO K3
           READ BF
           DISPLAY "BOTH B1-AFTER " S3
           MOVE 2 TO K3
           READ BF
           DISPLAY "BOTH B2-AFTER " S3
           CLOSE AM1
           CLOSE BF
           STOP RUN.
