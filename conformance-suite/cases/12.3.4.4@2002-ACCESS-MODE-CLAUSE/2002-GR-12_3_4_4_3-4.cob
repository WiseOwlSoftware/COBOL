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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Dynamic: records may be accessed sequentially, randomly, or
      *> both. But the test DISPLAYs WS-KEY, an unedited numeric item,
      *> which breaks the portability rule; by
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
       01  WS-KEY-E PIC ZZZ9.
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
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "NEXT " RREC " " WS-KEY-E
           MOVE 1 TO WS-KEY
           READ RFILE
           DISPLAY "RANDOM " RREC
           READ RFILE NEXT RECORD
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "NEXT " RREC " " WS-KEY-E
           CLOSE RFILE
           STOP RUN.
