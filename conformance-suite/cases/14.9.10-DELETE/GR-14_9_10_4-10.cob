      *>--- conformance-case
      *> id: GR-14_9_10_4-10
      *> rules: [GR-14.9.10.4-10, 2014-GR-14.9.9.3-10]
      *> accept: {from: 2014}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR10 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "DELSTAT.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 1 TO WS-KEY
           MOVE "REC1" TO RREC
           WRITE RREC INVALID KEY CONTINUE END-WRITE
           MOVE 2 TO WS-KEY
           MOVE "REC2" TO RREC
           WRITE RREC INVALID KEY CONTINUE END-WRITE
           CLOSE RFILE
           OPEN I-O RFILE
           MOVE 1 TO WS-KEY
           MOVE "XX" TO WS-STAT
           DELETE RFILE RECORD INVALID KEY CONTINUE END-DELETE
           DISPLAY "DEL1 " WS-STAT
           MOVE "XX" TO WS-STAT
           DELETE RFILE RECORD INVALID KEY CONTINUE END-DELETE
           DISPLAY "DEL2 " WS-STAT
           MOVE 2 TO WS-KEY
           MOVE "XX" TO WS-STAT
           DELETE RFILE RECORD INVALID KEY CONTINUE END-DELETE
           DISPLAY "DEL3 " WS-STAT
           CLOSE RFILE
           STOP RUN.
