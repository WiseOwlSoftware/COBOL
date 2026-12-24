      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-18
      *> rules: [2002-GR-14.8.33.3-18, 2014-GR-14.9.33.3-18]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR18 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RWREL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 1 TO WS-KEY
           MOVE "AAAAAAAAAA" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE
           CLOSE RFILE
           OPEN I-O RFILE
           MOVE 2 TO WS-KEY
           MOVE "BBBBBBBBBB" TO RREC
           REWRITE RREC
               INVALID KEY DISPLAY "INVALID 2"
               NOT INVALID KEY DISPLAY "VALID 2"
           END-REWRITE
           MOVE 1 TO WS-KEY
           REWRITE RREC
               INVALID KEY DISPLAY "INVALID 1"
               NOT INVALID KEY DISPLAY "VALID 1"
           END-REWRITE
           DISPLAY "STATUS " WS-STAT
           CLOSE RFILE
           STOP RUN.
