      *>--- conformance-case
      *> id: 2002-GR-9_1_12_7-1
      *> rules: [2002-GR-9.1.12.7-1]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.7 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 9.1.12.7 GR1: I-O status = 51 ... unsuccessful due to an
      *> attempt to access a record that is currently locked by another
      *> file connector; what the text leaves to the implementor, which
      *> this test does not show: B.3 says LOCK MODE and all record
      *> locking phrases 'are dependent on the capability of the
      *> processor', and the SHARING clause and phrase likewise. A
      *> processor without record locking never sets 51, so S2=51 is not
      *> portable (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-28); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOST51.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               LOCK MODE IS MANUAL
               FILE STATUS IS S1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  K1 PIC 9(4) VALUE 0.
       01  S1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       M-1.
           OPEN OUTPUT F1
           MOVE 1 TO K1
           MOVE "RECORD-ONE" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           MOVE 1 TO K1
           READ F1
           DISPLAY "S1=" S1
           DISPLAY "R1=" R1
           CLOSE F1
           STOP RUN.
