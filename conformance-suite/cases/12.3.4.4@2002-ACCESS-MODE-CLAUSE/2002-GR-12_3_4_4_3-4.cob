      *>--- conformance-case
      *> id: 2002-GR-12_3_4_4_3-4
      *> rules: [2002-GR-12.3.4.4.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.4.3 GR4 (ACCESS MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNACC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "DYNREL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 1 TO WS-KEY
           MOVE "ALPHA" TO RREC
           WRITE RREC
           MOVE 2 TO WS-KEY
           MOVE "BRAVO" TO RREC
           WRITE RREC
           MOVE 3 TO WS-KEY
           MOVE "DELTA" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 2 TO WS-KEY
           READ RFILE
           DISPLAY "RANDOM " RREC
           READ RFILE NEXT RECORD
           DISPLAY "NEXT " RREC " " WS-KEY
           MOVE 1 TO WS-KEY
           READ RFILE
           DISPLAY "RANDOM " RREC
           READ RFILE NEXT RECORD
           DISPLAY "NEXT " RREC " " WS-KEY
           CLOSE RFILE
           STOP RUN.
