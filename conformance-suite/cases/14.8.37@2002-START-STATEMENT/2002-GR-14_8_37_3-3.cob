      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-3
      *> rules: [2002-GR-14.8.37.3-3]
      *> accept: [2002]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2002:9.1.15, NOTE).
      *> §2002:14.8.37.3 GR3 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLOCK3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "STLOCK3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT F3 ASSIGN TO "STLOCK3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K3
               FILE STATUS IS ST3
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
           SELECT F4 ASSIGN TO "STLOCK3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K4
               FILE STATUS IS ST4
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD FS BLOCK CONTAINS 1 RECORDS.
       01 S-REC PIC X(4).
       FD F3 BLOCK CONTAINS 1 RECORDS.
       01 R3-REC PIC X(4).
       FD F4 BLOCK CONTAINS 1 RECORDS.
       01 R4-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 ST3 PIC XX.
       01 ST4 PIC XX.
       01 K3  PIC 9(4).
       01 K4  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
           OPEN I-O F3.
           OPEN I-O F4.
           MOVE 1 TO K3.
           READ F3.
           DISPLAY "READ3=" ST3 " " R3-REC.
           MOVE 1 TO K4.
           START F4 KEY IS EQUAL TO K4.
           DISPLAY "START4=" ST4.
           MOVE 2 TO K3.
           START F3 KEY IS EQUAL TO K3.
           DISPLAY "START3=" ST3.
           MOVE 1 TO K4.
           READ F4.
           DISPLAY "READ4-1=" ST4.
           MOVE 2 TO K4.
           READ F4.
           DISPLAY "READ4-2=" ST4 " " R4-REC.
           CLOSE F3.
           CLOSE F4.
           STOP RUN.
