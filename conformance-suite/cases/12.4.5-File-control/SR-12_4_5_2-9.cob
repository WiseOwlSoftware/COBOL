      *>--- conformance-case
      *> id: SR-12_4_5_2-9
      *> rules: [SR-12.4.5.2-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.2 SR9 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           MOVE 2 TO WS-KEY
           MOVE "BBBBB" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "ERR"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "AAAAA" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "ERR"
           END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 2 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "ERR"
           END-READ
           DISPLAY RREC
           MOVE 1 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "ERR"
           END-READ
           DISPLAY RREC
           CLOSE RFILE
           STOP RUN.
