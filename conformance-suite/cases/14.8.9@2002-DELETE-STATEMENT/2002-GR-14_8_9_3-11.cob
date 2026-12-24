      *>--- conformance-case
      *> id: 2002-GR-14_8_9_3-11
      *> rules: [2002-GR-14.8.9.3-11, 2014-GR-14.9.9.3-4]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-15, 2002-B.3-16, 2014-A.3-25, 2014-A.3-26]
      *> source-format: fixed
      *>---
      *> §2002:14.8.9.3 GR11 (DELETE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RFILE.DAT"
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
           MOVE "RECORD-ONE" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE
           CLOSE RFILE
           OPEN I-O RFILE
           MOVE 1 TO WS-KEY
           DELETE RFILE RECORD
               INVALID KEY DISPLAY "DELETE 1 INVALID"
               NOT INVALID KEY DISPLAY "DELETE 1 OK"
           END-DELETE
           MOVE 2 TO WS-KEY
           DELETE RFILE RECORD
               INVALID KEY DISPLAY "DELETE 2 INVALID"
               NOT INVALID KEY DISPLAY "DELETE 2 OK"
           END-DELETE
           MOVE 1 TO WS-KEY
           DELETE RFILE RECORD
               INVALID KEY DISPLAY "DELETE 1 AGAIN INVALID"
               NOT INVALID KEY DISPLAY "DELETE 1 AGAIN OK"
           END-DELETE
           DISPLAY "DONE"
           CLOSE RFILE
           STOP RUN.
