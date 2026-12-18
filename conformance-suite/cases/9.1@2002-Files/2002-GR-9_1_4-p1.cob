      *>--- conformance-case
      *> id: 2002-GR-9_1_4-p1
      *> rules: [2002-GR-9.1.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.4 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FCDATA"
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
           OPEN INPUT F1
           DISPLAY "OUTPUT " WS-FS
           CLOSE F1
           OPEN EXTEND F1
           OPEN INPUT F1
           DISPLAY "EXTEND " WS-FS
           CLOSE F1
           OPEN I-O F1
           OPEN INPUT F1
           DISPLAY "I-O " WS-FS
           CLOSE F1
           OPEN INPUT F1
           OPEN INPUT F1
           DISPLAY "INPUT " WS-FS
           CLOSE F1
           CLOSE F1
           DISPLAY "CLOSED " WS-FS
           STOP RUN.
