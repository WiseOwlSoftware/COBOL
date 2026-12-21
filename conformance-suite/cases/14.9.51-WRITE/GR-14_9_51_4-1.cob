      *>--- conformance-case
      *> id: GR-14_9_51_4-1
      *> rules: [GR-14.9.51.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.4 GR1 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRSTAT.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC                PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT                PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "XX" TO WS-STAT
           MOVE "HELLO" TO OUT-REC
           WRITE OUT-REC
           DISPLAY "WRITE STATUS " WS-STAT
           MOVE "YY" TO WS-STAT
           MOVE "WORLD" TO OUT-REC
           WRITE OUT-REC
           DISPLAY "WRITE STATUS " WS-STAT
           CLOSE OUT-FILE
           STOP RUN.
