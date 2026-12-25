      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-30
      *> rules: [2014-GR-14.9.47.3-30, GR-14.9.51.4-33,
      *>    2014-GR-14.9.47.3-26, 2002-GR-14.8.47.3-29,
      *>    GR-14.9.51.4-29]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.3 GR30 (WRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3REL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "d3rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1 FILE STATUS IS S1
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER.
           SELECT F2 ASSIGN TO "d3rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2 FILE STATUS IS S2
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 K1 PIC 9(4).
       01 K2 PIC 9(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1
           MOVE 1 TO K1 MOVE "SEED" TO R1 WRITE R1 END-WRITE
           CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           MOVE 1 TO K1 READ F1 WITH LOCK END-READ
           DISPLAY "LOCKED " S1
           MOVE 1 TO K2 MOVE "DUPL" TO R2
           WRITE R2 INVALID KEY CONTINUE END-WRITE
           DISPLAY "DUPWRITE " S2
           CLOSE F2 CLOSE F1
           STOP RUN.
