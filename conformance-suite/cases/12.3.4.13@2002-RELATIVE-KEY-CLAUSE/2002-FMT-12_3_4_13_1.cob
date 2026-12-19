      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_13_1
      *> rules: [2002-FMT-12.3.4.13.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.13.1 (RELATIVE KEY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> test DISPLAYs WS-KEY, an unedited numeric item, which the
      *> portability rules forbid. It also never opens RFILE, so its
      *> output does not depend on the RELATIVE KEY clause; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELKEYF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 3 TO WS-KEY
           MOVE "THREE" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "W3 INVALID"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "FIRST" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "W1 INVALID"
           END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 3 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "R3 INVALID"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           MOVE 1 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "R1 INVALID"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           MOVE 2 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "R2 INVALID"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           CLOSE RFILE
           STOP RUN.
