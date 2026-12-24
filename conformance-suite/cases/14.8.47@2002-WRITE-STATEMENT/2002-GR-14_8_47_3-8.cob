      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-8
      *> rules: [2002-GR-14.8.47.3-8, 2014-FMT-14.9.47.1,
      *>    2014-GR-14.9.47.3-9]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2002:9.1.15, NOTE).
      *> §2002:14.8.47.3 GR8 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W2S07LK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "w2s07lk.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1 FILE STATUS IS S1
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER.
           SELECT F2 ASSIGN TO "w2s07lk.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2 FILE STATUS IS S2
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD F1 BLOCK CONTAINS 1 RECORDS.
       01 R1 PIC X(4).
       FD F2 BLOCK CONTAINS 1 RECORDS.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 K1 PIC 9(4).
       01 K2 PIC 9(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1 CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           MOVE 1 TO K1 MOVE "LOCK" TO R1
           WRITE R1 WITH LOCK END-WRITE
           DISPLAY "W1 " S1
           MOVE 2 TO K1 MOVE "FREE" TO R1
           WRITE R1 END-WRITE
           DISPLAY "W2 " S1
           MOVE 1 TO K2 READ F2 END-READ
           DISPLAY "READ1 " S2
           MOVE 2 TO K2 READ F2 END-READ
           DISPLAY "READ2 " S2 " " R2
           CLOSE F2 CLOSE F1
           STOP RUN.
