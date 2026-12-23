      *>--- conformance-case
      *> id: GR-14_9_35_4-22
      *> rules: [GR-14.9.35.4-22, GR-9.1.13.5-1, DOC-A.3-32, DOC-A.3-35]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.4 GR22 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSEQKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "RWSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "AAAA" TO IDX-KEY
           MOVE "ORIGINAL" TO IDX-DATA
           WRITE IDX-REC
           MOVE "BBBB" TO IDX-KEY
           MOVE "ORIGINAL" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN I-O IDX-FILE
           READ IDX-FILE NEXT RECORD
           MOVE "CHANGED1" TO IDX-DATA
           REWRITE IDX-REC
               INVALID KEY DISPLAY "UNEXPECTED INVALID"
           END-REWRITE
           DISPLAY "REWRITE1 " WS-STAT
           READ IDX-FILE NEXT RECORD
           MOVE "ZZZZ" TO IDX-KEY
           MOVE "CHANGED2" TO IDX-DATA
           REWRITE IDX-REC
               INVALID KEY DISPLAY "INVALID KEY"
           END-REWRITE
           DISPLAY "REWRITE2 " WS-STAT
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           READ IDX-FILE NEXT RECORD
           DISPLAY IDX-KEY " " IDX-DATA
           READ IDX-FILE NEXT RECORD
           DISPLAY IDX-KEY " " IDX-DATA
           CLOSE IDX-FILE
           STOP RUN.
