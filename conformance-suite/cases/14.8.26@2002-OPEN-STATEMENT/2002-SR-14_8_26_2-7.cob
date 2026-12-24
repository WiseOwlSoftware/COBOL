      *>--- conformance-case
      *> id: 2002-SR-14_8_26_2-7
      *> rules: [2002-SR-14.8.26.2-7]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.2 SR7 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TESTFIO"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC                PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT             PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "AAAA" TO TREC
           WRITE TREC
           MOVE "BBBB" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           MOVE "XXXX" TO TREC
           REWRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY TREC
           READ TFILE
           DISPLAY TREC
           CLOSE TFILE
           STOP RUN.
