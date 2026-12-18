      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-13
      *> rules: [2002-GR-14.8.29.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR13 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "RLENF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-WFS.
           SELECT RF ASSIGN TO "RLENF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-RFS.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WREC PIC X(20).
       FD  RF.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-WFS PIC XX.
       01  WS-RFS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WF
           MOVE "ABCDEFGHIJKLMNOPQRST" TO WREC
           WRITE WREC
           CLOSE WF
           OPEN INPUT RF
           READ RF
           DISPLAY WS-RFS " " RREC
           CLOSE RF
           STOP RUN.
