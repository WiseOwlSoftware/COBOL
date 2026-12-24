      *>--- conformance-case
      *> id: 2002-GR-14_8_43_3-2
      *> rules: [2002-GR-14.8.43.3-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.43.3 GR2 (UNLOCK statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLK1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "UNLKF1"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1
           MOVE "XX" TO WS-FS
           UNLOCK F1 RECORDS
           DISPLAY WS-FS
           DISPLAY F1-REC
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
