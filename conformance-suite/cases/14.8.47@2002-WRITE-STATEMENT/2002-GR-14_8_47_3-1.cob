      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-1
      *> rules: [2002-GR-14.8.47.3-1, 2014-GR-14.9.47.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR1 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRT48.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "WRT48.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
       ERR-PARA.
           DISPLAY "WRITE " WS-STAT
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "ABCDEFGHIJ" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           DISPLAY "OPEN " WS-STAT
           MOVE "KLMNOPQRST" TO TREC
           WRITE TREC
           DISPLAY "WRITE ACCEPTED"
           CLOSE TFILE
           STOP RUN.
