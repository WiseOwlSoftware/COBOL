      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-6-2
      *> rules: [2002-GR-14.8.29.3-6, 2014-FMT-12.4.4.1,
      *>    2014-GR-14.9.29.3-7]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2002-B.3-28, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR6 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RD07A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT F1 ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               FILE STATUS IS ST1
               SHARING WITH READ ONLY.
           SELECT F2 ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               FILE STATUS IS ST2
               SHARING WITH READ ONLY.
           SELECT F3 ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K3
               FILE STATUS IS ST3
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
           SELECT F4 ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K4
               FILE STATUS IS ST4
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC PIC X(4).
       FD F1.
       01 R1-REC PIC X(4).
       FD F2.
       01 R2-REC PIC X(4).
       FD F3.
       01 R3-REC PIC X(4).
       FD F4.
       01 R4-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 ST3 PIC XX.
       01 ST4 PIC XX.
       01 K1  PIC 9(4).
       01 K2  PIC 9(4).
       01 K3  PIC 9(4).
       01 K4  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
           OPEN INPUT F1.
           OPEN INPUT F2.
           MOVE 1 TO K1.
           READ F1 WITH LOCK.
           DISPLAY "R1=" ST1 " " R1-REC.
           MOVE 1 TO K2.
           READ F2.
           DISPLAY "R2=" ST2 " " R2-REC.
           CLOSE F1.
           CLOSE F2.
           OPEN INPUT F3.
           OPEN INPUT F4.
           MOVE 1 TO K3.
           READ F3.
           DISPLAY "R3=" ST3 " " R3-REC.
           MOVE 1 TO K4.
           READ F4.
           DISPLAY "R4=" ST4.
           CLOSE F3.
           CLOSE F4.
           STOP RUN.
