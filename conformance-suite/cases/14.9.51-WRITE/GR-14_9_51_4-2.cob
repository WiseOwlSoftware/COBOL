      *>--- conformance-case
      *> id: GR-14_9_51_4-2
      *> rules: [GR-14.9.51.4-2, 2014-GR-14.9.47.3-10]
      *> accept: {from: 2014}
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR2 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.51.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRFPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "WRFPIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC XX.
           05 IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS       PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "10" TO IDX-KEY
           MOVE "AAAAA" TO IDX-DATA
           WRITE IDX-REC
           MOVE "20" TO IDX-KEY
           MOVE "BBBBB" TO IDX-DATA
           WRITE IDX-REC
           MOVE "30" TO IDX-KEY
           MOVE "CCCCC" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN I-O IDX-FILE
           MOVE "10" TO IDX-KEY
           START IDX-FILE KEY IS EQUAL TO IDX-KEY
           READ IDX-FILE NEXT RECORD
           DISPLAY IDX-REC
           MOVE "05" TO IDX-KEY
           MOVE "EEEEE" TO IDX-DATA
           WRITE IDX-REC
           READ IDX-FILE NEXT RECORD
           DISPLAY IDX-REC
           CLOSE IDX-FILE
           STOP RUN.
