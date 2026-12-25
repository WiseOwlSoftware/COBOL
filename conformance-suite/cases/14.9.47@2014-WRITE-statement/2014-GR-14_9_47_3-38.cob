      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-38
      *> rules: [2014-GR-14.9.47.3-38, GR-14.9.51.4-42,
      *>    2002-GR-14.8.47.3-37]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.3 GR38 (WRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R67IX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "r67ix.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K1 ALTERNATE RECORD KEY IS A1
               FILE STATUS IS S1
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER.
           SELECT F2 ASSIGN TO "r67ix.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K2 ALTERNATE RECORD KEY IS A2
               FILE STATUS IS S2
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 K1 PIC X(4).
          05 A1 PIC X(4).
       FD F2.
       01 R2.
          05 K2 PIC X(4).
          05 A2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1
           MOVE "AAAAXXXX" TO R1
           WRITE R1 END-WRITE
           CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           MOVE "AAAA" TO K1
           READ F1 WITH LOCK END-READ
           DISPLAY "LOCKED " S1
           MOVE "AAAA" TO K2
           READ F2 END-READ
           DISPLAY "HELD " S2
           MOVE "AAAAYYYY" TO R2
           WRITE R2 INVALID KEY DISPLAY "PRIME INVALID"
               NOT INVALID KEY DISPLAY "PRIME WRITTEN"
           END-WRITE
           DISPLAY "PRIME " S2
           MOVE "BBBBXXXX" TO R2
           WRITE R2 INVALID KEY DISPLAY "ALTERNATE INVALID"
               NOT INVALID KEY DISPLAY "ALTERNATE WRITTEN"
           END-WRITE
           DISPLAY "ALTERNATE " S2
           CLOSE F2
           CLOSE F1
           STOP RUN.
