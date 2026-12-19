      *>--- conformance-case
      *> id: SR-12_4_5_2-8
      *> rules: [SR-12.4.5.2-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.2 SR8 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(3).
           05 IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "002" TO IDX-KEY
           MOVE "BRAVO" TO IDX-DATA
           WRITE IDX-REC
           MOVE "001" TO IDX-KEY
           MOVE "ALPHA" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "002" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
           DISPLAY WS-STAT
           DISPLAY IDX-DATA
           MOVE "000" TO IDX-KEY
           START IDX-FILE KEY IS NOT LESS THAN IDX-KEY
           READ IDX-FILE NEXT RECORD
           DISPLAY IDX-KEY IDX-DATA
           READ IDX-FILE NEXT RECORD
           DISPLAY IDX-KEY IDX-DATA
           CLOSE IDX-FILE
           STOP RUN.
