      *>--- conformance-case
      *> id: 2002-SR-12_3_4_2-11
      *> rules: [2002-SR-12.3.4.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.2 SR11 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELTSTF"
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
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 3 TO WS-KEY
           MOVE "THIRD" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "BAD W3"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "FIRST" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "BAD W1"
           END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 3 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "BAD R3"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           MOVE 2 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "NO REC 2"
               NOT INVALID KEY DISPLAY "BAD R2"
           END-READ
           MOVE 1 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "BAD R1"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           CLOSE RFILE
           STOP RUN.
