      *>--- conformance-case
      *> id: 2002-SR-14_8_9_2-1
      *> rules: [2002-SR-14.8.9.2-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-15, 2002-B.3-16]
      *> source-format: fixed
      *>---
      *> §2002:14.8.9.2 SR1 (DELETE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "DELREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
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
           MOVE 1 TO WS-KEY
           MOVE "AAAAA" TO RREC
           WRITE RREC INVALID KEY DISPLAY "W1 FAIL" END-WRITE
           MOVE 2 TO WS-KEY
           MOVE "BBBBB" TO RREC
           WRITE RREC INVALID KEY DISPLAY "W2 FAIL" END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "CCCCC" TO RREC
           WRITE RREC INVALID KEY DISPLAY "W3 FAIL" END-WRITE
           CLOSE RFILE
           OPEN I-O RFILE
           MOVE 2 TO WS-KEY
           DELETE RFILE RECORD
               INVALID KEY DISPLAY "DEL FAIL"
               NOT INVALID KEY DISPLAY "DELETED"
           END-DELETE
           MOVE 2 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "GONE"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           MOVE 1 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "R1 FAIL"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           READ RFILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY RREC
           END-READ
           CLOSE RFILE
           STOP RUN.
