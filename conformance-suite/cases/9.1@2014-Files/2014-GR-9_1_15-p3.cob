      *>--- conformance-case
      *> id: 2014-GR-9_1_15-p3
      *> rules: [2014-GR-9.1.15-p3]
      *> accept: [2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2014:9.1.15, NOTE).
      *> §2014:9.1.15 p3 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r30 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMML.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "pmm.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K0 FILE STATUS IS S0
               .
           SELECT B ASSIGN TO "pmm.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K1 FILE STATUS IS S1
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               WITH LOCK ON MULTIPLE RECORDS.
           SELECT C ASSIGN TO "pmm.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K2 FILE STATUS IS S2
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD A BLOCK CONTAINS 1 RECORDS.
       01 RA PIC X(4).
       FD B BLOCK CONTAINS 1 RECORDS.
       01 RB PIC X(4).
       FD C BLOCK CONTAINS 1 RECORDS.
       01 RC PIC X(4).
       WORKING-STORAGE SECTION.
       01 S0 PIC XX.
       01 K0 PIC 9(4).
       01 S1 PIC XX.
       01 K1 PIC 9(4).
       01 S2 PIC XX.
       01 K2 PIC 9(4).
       PROCEDURE DIVISION.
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
           MOVE 2 TO K1
           MOVE "TWO" TO RB
           WRITE RB WITH LOCK
           MOVE 3 TO K1
           MOVE "THR" TO RB
           WRITE RB
           MOVE 1 TO K2
           READ C
           DISPLAY "HELD-1 " S2
           MOVE 2 TO K2
           READ C
           DISPLAY "HELD-2 " S2
           MOVE 3 TO K2
           READ C
           DISPLAY "FREE-3 " S2
           UNLOCK B RECORDS
           MOVE 1 TO K2
           READ C
           DISPLAY "AFTER-1 " S2
           MOVE 2 TO K2
           READ C
           DISPLAY "AFTER-2 " S2
           CLOSE B
           CLOSE C
           STOP RUN.
