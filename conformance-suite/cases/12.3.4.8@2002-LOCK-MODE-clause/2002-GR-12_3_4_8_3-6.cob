      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-6
      *> rules: [2002-GR-12.3.4.8.3-6]
      *> accept: [2002]
      *> requires: [2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.8.3 GR6 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR6: single record locking allows only one record
      *> locked per file connector; any I-O statement except START
      *> releases the previously locked record. 9.1.15 gives details;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR2: 'If the processor does not support record
      *> locking, record locks have no effect'. B.3 item 28 makes LOCK
      *> MODE and locking processor-dependent, so status 51 versus 00 on
      *> F2's read is not portable (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKSGL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKR.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX VALUE SPACES.
       01  S1 PIC XX VALUE SPACES.
       01  R1 PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAA" TO F1-REC
           WRITE F1-REC
           MOVE "BBB" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
           MOVE FS1 TO S1
           MOVE F1-REC TO R1
           READ F1
           DISPLAY S1 FS1
           DISPLAY R1 F1-REC
           CLOSE F1
           STOP RUN.
