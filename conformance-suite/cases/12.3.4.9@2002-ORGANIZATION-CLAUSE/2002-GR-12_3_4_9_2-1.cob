      *>--- conformance-case
      *> id: 2002-GR-12_3_4_9_2-1
      *> rules: [2002-GR-12.3.4.9.2-1, 2014-GR-12.1-p1, 2014-GR-12.4-p1,
      *>    2014-GR-12.4.3-p1, 2014-GR-12.4.4-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.9.2 GR1 (ORGANIZATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-ACC ASSIGN TO "ORGREL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT RND-ACC ASSIGN TO "ORGREL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-ACC.
       01  SEQ-REC PIC X(10).
       FD  RND-ACC.
       01  RND-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-ACC
           MOVE "RECORD-ONE" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "RECORD-TWO" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "RECORD-TRI" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-ACC
           OPEN INPUT RND-ACC
           MOVE 2 TO WS-KEY
           READ RND-ACC
           DISPLAY WS-STAT
           DISPLAY RND-REC
           CLOSE RND-ACC
           STOP RUN.
