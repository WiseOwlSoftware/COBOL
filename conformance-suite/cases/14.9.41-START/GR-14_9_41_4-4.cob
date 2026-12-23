      *>--- conformance-case
      *> id: GR-14_9_41_4-4
      *> rules: [GR-14.9.41.4-4, GR-14.9.41.1-p1, 2014-GR-14.9.37.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.4 GR4 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "STSTATF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "0001" TO IKEY
           MOVE "AAA" TO IDATA
           WRITE IREC
           MOVE "0003" TO IKEY
           MOVE "CCC" TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "XX" TO WS-STAT
           MOVE "0003" TO IKEY
           START IFILE KEY = IKEY
               INVALID KEY DISPLAY "INVALID-1"
               NOT INVALID KEY DISPLAY "VALID-1"
           END-START
           DISPLAY "S1 " WS-STAT
           MOVE "XX" TO WS-STAT
           MOVE "0009" TO IKEY
           START IFILE KEY = IKEY
               INVALID KEY DISPLAY "INVALID-2"
               NOT INVALID KEY DISPLAY "VALID-2"
           END-START
           DISPLAY "S2 " WS-STAT
           CLOSE IFILE
           STOP RUN.
