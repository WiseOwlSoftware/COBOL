      *>--- conformance-case
      *> id: GR-12_4_5_9_4-8
      *> rules: [GR-12.4.5.9.4-8]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.9.4 GR8 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.4.5.9.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKTS2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LFILE1 ASSIGN TO "LOCKTS2F"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY1
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-FS1.
           SELECT LFILE2 ASSIGN TO "LOCKTS2F"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY2
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  LFILE1.
       01  LREC1 PIC X(10).
       FD  LFILE2.
       01  LREC2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY1 PIC 9(4).
       01  WS-KEY2 PIC 9(4).
       01  WS-FS1  PIC XX.
       01  WS-FS2  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LFILE1
           MOVE 1 TO WS-KEY1
           MOVE "ORIGINAL" TO LREC1
           WRITE LREC1
           CLOSE LFILE1
           OPEN I-O SHARING WITH ALL OTHER LFILE1
           OPEN I-O SHARING WITH ALL OTHER LFILE2
           MOVE 1 TO WS-KEY1 WS-KEY2
           READ LFILE1 WITH LOCK
           DISPLAY "READ1 " WS-FS1
           READ LFILE2
           DISPLAY "READ2 " WS-FS2
           UNLOCK LFILE1
           READ LFILE2
           DISPLAY "READ2 " WS-FS2 " " LREC2
           CLOSE LFILE1
           CLOSE LFILE2
           STOP RUN.
