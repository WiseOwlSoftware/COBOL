      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-6
      *> rules: [2002-GR-12.3.4.8.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.8.3 GR6 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKSGL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKR.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "LOCKR.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(3).
       FD  F2.
       01  F2-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       01  RK PIC 9(4).
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAA" TO F1-REC
           WRITE F1-REC
           MOVE "BBB" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           READ F1
           MOVE 1 TO RK
           READ F2
           MOVE FS2 TO S1
           READ F1
           MOVE 1 TO RK
           READ F2
           MOVE FS2 TO S2
           DISPLAY S1 S2
           DISPLAY F2-REC
           CLOSE F2
           CLOSE F1
           STOP RUN.
