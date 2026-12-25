      *>--- conformance-case
      *> id: GR-14_9_27_4-23
      *> rules: [GR-14.9.27.4-23, 2014-GR-12.4.4.14.2-1,
      *>    2014-GR-14.9.26.3-22, GR-9.1.15-p2, 2014-SR-8.10-T1.50,
      *>    SR-8.10-T3.2]
      *> accept: {from: 2014}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4 GR23 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.27.4 GR23) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHROVR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHROVR.DAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS WS-ST1.
           SELECT F2 ASSIGN TO "SHROVR.DAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS WS-ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-ST1 PIC XX.
       01  WS-ST2 PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "HELLO" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT SHARING WITH READ ONLY F1
           DISPLAY "F1 " WS-ST1
           OPEN INPUT SHARING WITH READ ONLY F2
           DISPLAY "F2 " WS-ST2
           READ F2
           DISPLAY R2
           CLOSE F2
           CLOSE F1
           STOP RUN.
