      *>--- conformance-case
      *> id: 2002-GR-12_3_4_3-7
      *> rules: [2002-GR-12.3.4.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.3 GR7 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELTEST.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 3 TO WS-KEY
           MOVE "THIRD" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "BAD WRITE 3"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "FIRST" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "BAD WRITE 1"
           END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 3 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "BAD READ 3"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           MOVE 1 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "BAD READ 1"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           MOVE 2 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "NO RECORD 2"
               NOT INVALID KEY DISPLAY "FOUND 2"
           END-READ
           CLOSE RFILE
           STOP RUN.
