      *>--- conformance-case
      *> id: GR-12_4_5_9_4-5
      *> rules: [GR-12.4.5.9.4-5, 2014-GR-12.4.4.8.3-5]
      *> accept: {from: 2014}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.9.4 GR5 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.4.5.9.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKMAN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LKFILE1 ASSIGN TO "LKMANF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY1
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-FS1.
           SELECT LKFILE2 ASSIGN TO "LKMANF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY2
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  LKFILE1.
       01  REC1 PIC X(10).
       FD  LKFILE2.
       01  REC2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY1 PIC 9(4).
       01  WS-KEY2 PIC 9(4).
       01  WS-FS1  PIC XX.
       01  WS-FS2  PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT LKFILE1
           MOVE 1 TO WS-KEY1
           MOVE "ALPHA" TO REC1
           WRITE REC1
           CLOSE LKFILE1
           OPEN I-O SHARING WITH ALL OTHER LKFILE1
           OPEN I-O SHARING WITH ALL OTHER LKFILE2
           MOVE 1 TO WS-KEY1
           READ LKFILE1
           MOVE 1 TO WS-KEY2
           READ LKFILE2
           DISPLAY "NOLOCK " WS-FS1 " " WS-FS2
           READ LKFILE1 WITH LOCK
           READ LKFILE2
           DISPLAY "LOCK " WS-FS1 " " WS-FS2
           CLOSE LKFILE1
           CLOSE LKFILE2
           STOP RUN.
