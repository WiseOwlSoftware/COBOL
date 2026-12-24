      *>--- conformance-case
      *> id: 2002-GR-14_6_8_2-2
      *> rules: [2002-GR-14.6.8.2-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.6.8.2 GR2 (RETRY phrase). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETRYSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "RETRYTST"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC                PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT             PIC XX.
       01  WS-BIG              PIC 9(9) VALUE 999999999.
       01  WS-SECS             PIC 9V99 VALUE 0.25.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "ALPHA" TO TREC
           WRITE TREC
           MOVE "BETA" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           MOVE SPACES TO TREC
           READ TFILE RETRY FOR WS-BIG * 10 SECONDS
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY WS-STAT
           DISPLAY TREC
           MOVE SPACES TO TREC
           READ TFILE RETRY FOR WS-SECS SECONDS
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY WS-STAT
           DISPLAY TREC
           CLOSE TFILE
           STOP RUN.
