      *>--- conformance-case
      *> id: 2002-GR-12_3_4_12_3-1
      *> rules: [2002-GR-12.3.4.12.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.12.3 GR1 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKEYTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "RKEYIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "A001" TO IDX-KEY
           MOVE "FIRST" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "WRITE 1 FAILED"
               NOT INVALID KEY DISPLAY "WRITE 1 OK"
           END-WRITE
           MOVE "A002" TO IDX-KEY
           MOVE "SECOND" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "WRITE 2 FAILED"
               NOT INVALID KEY DISPLAY "WRITE 2 OK"
           END-WRITE
           MOVE "A001" TO IDX-KEY
           MOVE "DUPL" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "DUP REJECTED " WS-STAT
               NOT INVALID KEY DISPLAY "DUP ACCEPTED"
           END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "A001" TO IDX-KEY
           READ IDX-FILE
               INVALID KEY DISPLAY "READ FAILED"
               NOT INVALID KEY DISPLAY "A001=" IDX-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
