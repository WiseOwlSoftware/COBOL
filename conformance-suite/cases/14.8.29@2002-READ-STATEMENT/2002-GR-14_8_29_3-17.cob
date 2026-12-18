      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-17
      *> rules: [2002-GR-14.8.29.3-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR17 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDPREV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RDPREVF"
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
           MOVE "AAAAA" TO RREC
           WRITE RREC
           MOVE 2 TO WS-KEY
           MOVE "BBBBB" TO RREC
           WRITE RREC
           MOVE 3 TO WS-KEY
           MOVE "CCCCC" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN INPUT RFILE
           READ RFILE NEXT
           DISPLAY RREC
           READ RFILE NEXT
           DISPLAY RREC
           READ RFILE PREVIOUS
           DISPLAY RREC
           DISPLAY WS-KEY
           DISPLAY WS-STAT
           CLOSE RFILE
           STOP RUN.
