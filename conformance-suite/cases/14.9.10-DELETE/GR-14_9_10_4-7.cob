      *>--- conformance-case
      *> id: GR-14_9_10_4-7
      *> rules: [GR-14.9.10.4-7, 2014-FMT-12.4.4.1,
      *>    2014-GR-12.4.4.8.3-6, GR-12.4.5.9.4-6, 2002-GR-12.3.4.8.3-6,
      *>    FMT-12.4.5.1]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR7 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.10.4 GR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DELLOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K1
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               SHARING WITH ALL OTHER
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "DELLOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K2
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               SHARING WITH ALL OTHER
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
           OPEN OUTPUT F1
           MOVE 1 TO K1
           MOVE "REC1" TO R1
           WRITE R1
           MOVE 2 TO K1
           MOVE "REC2" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           MOVE 2 TO K1
           READ F1 WITH LOCK
           DISPLAY "READ2 " S1
           MOVE 1 TO K1
           DELETE F1 RECORD
           DISPLAY "DEL1 " S1
           MOVE 2 TO K2
           READ F2 WITH LOCK
           DISPLAY "F2READ2 " S2 " " R2(1:4)
           CLOSE F2
           CLOSE F1
           STOP RUN.
