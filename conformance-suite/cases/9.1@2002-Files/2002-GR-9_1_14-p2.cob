      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p2
      *> rules: [2002-GR-9.1.14-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO "SHRTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS WS-ST1.
           SELECT SF2 ASSIGN TO "SHRTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS WS-ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  SF1.
       01  SF1-REC PIC X(10).
       FD  SF2.
       01  SF2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST1 PIC XX.
       01  WS-ST2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF1
           MOVE "ABCDEFGHIJ" TO SF1-REC
           WRITE SF1-REC
           CLOSE SF1
           OPEN INPUT SHARING WITH READ ONLY SF1
           DISPLAY "OPEN1 " WS-ST1
           OPEN INPUT SF2
           DISPLAY "OPEN2 " WS-ST2
           READ SF2
           DISPLAY "READ " WS-ST2 " " SF2-REC
           CLOSE SF2
           CLOSE SF1
           STOP RUN.
