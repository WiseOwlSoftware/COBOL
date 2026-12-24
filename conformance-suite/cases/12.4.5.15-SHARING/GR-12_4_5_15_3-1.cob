      *>--- conformance-case
      *> id: GR-12_4_5_15_3-1
      *> rules: [GR-12.4.5.15.3-1, GR-9.1.15-p2, DOC-A.4.7-3,
      *>    DOC-A.4.7-5, 2014-GR-12.4.4.14.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.15.3 GR1 (SHARING clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:9.1.15 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS WS-FS1.
           SELECT F2 ASSIGN TO "SHRTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS1 PIC XX.
       01  WS-FS2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           DISPLAY "OPEN1 " WS-FS1
           OPEN INPUT F2
           DISPLAY "OPEN2 " WS-FS2
           CLOSE F1
           OPEN INPUT F2
           DISPLAY "OPEN3 " WS-FS2
           CLOSE F2
           STOP RUN.
