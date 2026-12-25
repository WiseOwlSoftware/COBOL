      *>--- conformance-case
      *> id: GR-14_9_35_4-23
      *> rules: [GR-14.9.35.4-23, GR-9.1.7.4-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.4 GR23 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "RWTSTIX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(3).
           05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "001" TO IKEY
           MOVE "AAAAA" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "WRITE FAIL " WS-STAT
           END-WRITE
           CLOSE IFILE
           OPEN I-O IFILE
           MOVE "002" TO IKEY
           MOVE "BBBBB" TO IDATA
           REWRITE IREC
               INVALID KEY DISPLAY "INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "REPLACED " WS-STAT
           END-REWRITE
           MOVE "001" TO IKEY
           MOVE "CCCCC" TO IDATA
           REWRITE IREC
               INVALID KEY DISPLAY "BAD " WS-STAT
               NOT INVALID KEY DISPLAY "OK " WS-STAT
           END-REWRITE
           MOVE SPACES TO IDATA
           MOVE "001" TO IKEY
           READ IFILE
               INVALID KEY DISPLAY "READ FAIL " WS-STAT
               NOT INVALID KEY DISPLAY IDATA
           END-READ
           CLOSE IFILE
           STOP RUN.
