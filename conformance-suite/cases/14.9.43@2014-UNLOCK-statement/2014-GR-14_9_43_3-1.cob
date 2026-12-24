      *>--- conformance-case
      *> id: 2014-GR-14_9_43_3-1
      *> rules: [2014-GR-14.9.43.3-1, 2014-FMT-14.9.43.1]
      *> accept: [2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2014:9.1.15, NOTE).
      *> §2014:14.9.43.3 GR1 (UNLOCK statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * header: portable: unverified (record locking)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ULK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "ulk.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT A ASSIGN TO "ulk.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS KA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS SA.
           SELECT B ASSIGN TO "ulk.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS KB
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD S BLOCK CONTAINS 1 RECORDS.
       01 S-REC PIC X(3).
       FD A BLOCK CONTAINS 1 RECORDS.
       01 A-REC PIC X(3).
       FD B BLOCK CONTAINS 1 RECORDS.
       01 B-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 KA PIC 9.
       01 KB PIC 9.
       01 SA PIC XX.
       01 SB PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT S
           MOVE "ONE" TO S-REC
           WRITE S-REC
           MOVE "TWO" TO S-REC
           WRITE S-REC
           MOVE "TRE" TO S-REC
           WRITE S-REC
           CLOSE S
           OPEN I-O SHARING WITH ALL OTHER A
           OPEN I-O SHARING WITH ALL OTHER B
           MOVE 1 TO KA
           READ A WITH LOCK
           MOVE 2 TO KA
           READ A WITH LOCK
           MOVE 3 TO KB
           READ B WITH LOCK
           MOVE 1 TO KB
           READ B
           DISPLAY "BEFORE1 " SB
           MOVE 2 TO KB
           READ B
           DISPLAY "BEFORE2 " SB
           UNLOCK A RECORDS
           MOVE 1 TO KB
           READ B
           DISPLAY "AFTER1 " SB
           MOVE 2 TO KB
           READ B
           DISPLAY "AFTER2 " SB
           MOVE 3 TO KA
           READ A
           DISPLAY "OTHER3 " SA
           CLOSE A B
           STOP RUN.
