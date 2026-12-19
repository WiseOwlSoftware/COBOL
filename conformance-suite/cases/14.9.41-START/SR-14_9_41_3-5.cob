      *>--- conformance-case
      *> id: SR-14_9_41_3-5
      *> rules: [SR-14.9.41.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.3 SR5 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  R-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 1 TO WS-KEY
           MOVE "REC-ONE" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "BAD WRITE" END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "REC-THREE" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "BAD WRITE" END-WRITE
           MOVE 5 TO WS-KEY
           MOVE "REC-FIVE" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "BAD WRITE" END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 2 TO WS-KEY
           START RFILE KEY IS NOT LESS THAN WS-KEY
               INVALID KEY DISPLAY "BAD START"
           END-START
           READ RFILE NEXT RECORD
               AT END DISPLAY "BAD READ"
           END-READ
           DISPLAY R-REC
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-KEY-E
           MOVE 5 TO WS-KEY
           START RFILE KEY IS EQUAL TO WS-KEY
               INVALID KEY DISPLAY "BAD START"
           END-START
           READ RFILE NEXT RECORD
               AT END DISPLAY "BAD READ"
           END-READ
           DISPLAY R-REC
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-KEY-E
           CLOSE RFILE
           STOP RUN.
