      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-3
      *> rules: [2002-GR-12.3.4.8.3-3]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2002-B.3-24, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.8.3 GR3 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKMD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LOCK-FILE ASSIGN TO "LOCKMD.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  LOCK-FILE.
       01  LOCK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SHARING WITH NO OTHER LOCK-FILE
           MOVE "AAAAA" TO LOCK-REC
           WRITE LOCK-REC
           CLOSE LOCK-FILE
           OPEN I-O SHARING WITH NO OTHER LOCK-FILE
           DISPLAY "OPEN " WS-STAT
           READ LOCK-FILE
           DISPLAY "READ " WS-STAT " " LOCK-REC
           MOVE "CCCCC" TO LOCK-REC
           REWRITE LOCK-REC
           DISPLAY "REWRITE " WS-STAT
           CLOSE LOCK-FILE
           OPEN INPUT SHARING WITH NO OTHER LOCK-FILE
           READ LOCK-FILE
           DISPLAY "FINAL " LOCK-REC
           CLOSE LOCK-FILE
           STOP RUN.
