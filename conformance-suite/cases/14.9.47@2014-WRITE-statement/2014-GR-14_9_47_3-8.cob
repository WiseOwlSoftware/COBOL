      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-8
      *> rules: [2014-GR-14.9.47.3-8]
      *> accept: [2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2014:9.1.15, NOTE).
      *> §2014:14.9.47.3 GR8 (WRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R67LK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "r67lk.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KA FILE STATUS IS SA
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               SHARING WITH ALL OTHER.
           SELECT FB ASSIGN TO "r67lk.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KB FILE STATUS IS SB
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD FA BLOCK CONTAINS 1 RECORDS.
       01 RA PIC X(4).
       FD FB BLOCK CONTAINS 1 RECORDS.
       01 RB PIC X(4).
       WORKING-STORAGE SECTION.
       01 SA PIC XX.
       01 SB PIC XX.
       01 KA PIC 9(4).
       01 KB PIC 9(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT FA
           MOVE 1 TO KA MOVE "ONE " TO RA WRITE RA END-WRITE
           MOVE 2 TO KA MOVE "TWO " TO RA WRITE RA END-WRITE
           CLOSE FA
           OPEN I-O FA
           OPEN I-O FB
           MOVE 1 TO KA READ FA WITH LOCK END-READ
           DISPLAY "LOCK1 " SA
           MOVE 1 TO KB READ FB END-READ
           DISPLAY "HELD1 " SB
           MOVE 2 TO KA MOVE "DUPL" TO RA
           WRITE RA INVALID KEY CONTINUE END-WRITE
           DISPLAY "DUP2 " SA
           MOVE 1 TO KB READ FB END-READ
           DISPLAY "FREE1 " SB
           MOVE 1 TO KA READ FA WITH LOCK END-READ
           DISPLAY "LOCK1 " SA
           MOVE 3 TO KA MOVE "THRE" TO RA
           WRITE RA WITH LOCK END-WRITE
           DISPLAY "WRITE3 " SA
           MOVE 1 TO KB READ FB END-READ
           DISPLAY "FREE1 " SB
           MOVE 3 TO KB READ FB END-READ
           DISPLAY "HELD3 " SB
           CLOSE FB
           CLOSE FA
           STOP RUN.
