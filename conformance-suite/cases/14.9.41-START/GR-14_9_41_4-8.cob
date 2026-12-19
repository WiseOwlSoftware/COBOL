      *>--- conformance-case
      *> id: GR-14_9_41_4-8
      *> rules: [GR-14.9.41.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.4 GR8 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "STRTREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 1 TO WS-KEY
           MOVE "REC1" TO R-REC
           PERFORM WRITE-PARA
           MOVE 2 TO WS-KEY
           MOVE "REC2" TO R-REC
           PERFORM WRITE-PARA
           MOVE 4 TO WS-KEY
           MOVE "REC4" TO R-REC
           PERFORM WRITE-PARA
           MOVE 5 TO WS-KEY
           MOVE "REC5" TO R-REC
           PERFORM WRITE-PARA
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 3 TO WS-KEY
           START RFILE
               INVALID KEY DISPLAY "START 3 INVALID"
               NOT INVALID KEY DISPLAY "START 3 OK"
           END-START
           MOVE 4 TO WS-KEY
           START RFILE
               INVALID KEY DISPLAY "START 4 INVALID"
               NOT INVALID KEY DISPLAY "START 4 OK"
           END-START
           READ RFILE NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY R-REC
           END-READ
           CLOSE RFILE
           STOP RUN.
       WRITE-PARA.
           WRITE R-REC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE.
