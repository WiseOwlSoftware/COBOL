      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-18
      *> rules: [2002-GR-14.8.33.3-18, 2014-GR-14.9.33.3-18]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR18 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The transfer of control "depends on the presence or absence of
      *> the optional INVALID KEY and NOT INVALID KEY phrases": the last
      *> two REWRITE statements have one phrase each. NOT INVALID KEY
      *> alone is not executed on an invalid key (23), nor INVALID KEY
      *> alone on success (00).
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
           MOVE 2 TO WS-KEY
           REWRITE RREC
               NOT INVALID KEY DISPLAY "NOT INVALID ALONE EXECUTED"
           END-REWRITE
           DISPLAY "NOT INVALID ALONE " WS-STAT
           MOVE 1 TO WS-KEY
           REWRITE RREC
               INVALID KEY DISPLAY "INVALID ALONE EXECUTED"
           END-REWRITE
           DISPLAY "INVALID ALONE " WS-STAT
           CLOSE RFILE
           STOP RUN.
