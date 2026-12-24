      *>--- conformance-case
      *> id: 2014-GR-14_9_29_3-11
      *> rules: [2014-GR-14.9.29.3-11]
      *> accept: [2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2014:9.1.15, NOTE).
      *> §2014:14.9.29.3 GR11 (READ statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "s11.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS S-FA.
           SELECT FB ASSIGN TO "s11.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KB
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS S-FB.
       DATA DIVISION.
       FILE SECTION.
       FD FA BLOCK CONTAINS 1 RECORDS.
       01 RA PIC X(4).
       FD FB BLOCK CONTAINS 1 RECORDS.
       01 RB PIC X(4).
       WORKING-STORAGE SECTION.
       01 KA PIC 9(4).
       01 KB PIC 9(4).
       01 S-FA PIC XX.
       01 S-FB PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FA
           MOVE 1 TO KA MOVE "AAAA" TO RA WRITE RA
           MOVE 2 TO KA MOVE "BBBB" TO RA WRITE RA
           MOVE 3 TO KA MOVE "CCCC" TO RA WRITE RA
           CLOSE FA
           OPEN I-O SHARING WITH ALL OTHER FA
           OPEN I-O SHARING WITH ALL OTHER FB
           MOVE 1 TO KA
           READ FA RECORD WITH LOCK
           END-READ
           DISPLAY "A1=" S-FA
           MOVE 2 TO KA
           READ FA RECORD WITH LOCK
           END-READ
           DISPLAY "A2=" S-FA
           MOVE 1 TO KB
           READ FB RECORD
           END-READ
           DISPLAY "B1=" S-FB
           MOVE 3 TO KA
           READ FA RECORD
           END-READ
           DISPLAY "A3=" S-FA
           MOVE 3 TO KB
           READ FB RECORD
           END-READ
           DISPLAY "B3=" S-FB
           MOVE 1 TO KA
           READ FA RECORD WITH NO LOCK
           END-READ
           DISPLAY "A4=" S-FA
           MOVE 1 TO KB
           READ FB RECORD
           END-READ
           DISPLAY "B4=" S-FB
           MOVE 2 TO KB
           READ FB RECORD
           END-READ
           DISPLAY "B5=" S-FB
           CLOSE FA FB
           STOP RUN.
