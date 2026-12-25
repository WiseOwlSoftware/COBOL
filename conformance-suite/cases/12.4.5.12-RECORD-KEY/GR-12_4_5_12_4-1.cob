      *>--- conformance-case
      *> id: GR-12_4_5_12_4-1
      *> rules: [GR-12.4.5.12.4-1, GR-9.1.7.4-p2, 2014-FMT-12.4.4.11.1,
      *>    GR-9.1.7.4-p1, 2014-GR-12.4.4.11.3-1, 2014-GR-9.1.7.3-p1,
      *>    2014-GR-9.1.7.3-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.12.4 GR1 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "RKTEST.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD IFILE.
       01 IREC.
          05 IKEY  PIC X(4).
          05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT IFILE
           MOVE "AAAA" TO IKEY
           MOVE "FIRST" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "W1 INVALID"
               NOT INVALID KEY DISPLAY "W1 OK"
           END-WRITE
           MOVE "BBBB" TO IKEY
           MOVE "SECND" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "W2 INVALID"
               NOT INVALID KEY DISPLAY "W2 OK"
           END-WRITE
           MOVE "AAAA" TO IKEY
           MOVE "DUPLI" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "W3 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "W3 OK"
           END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "AAAA" TO IKEY
           READ IFILE KEY IS IKEY
               INVALID KEY DISPLAY "READ INVALID"
               NOT INVALID KEY DISPLAY "READ " IDATA
           END-READ
           CLOSE IFILE
           STOP RUN.
