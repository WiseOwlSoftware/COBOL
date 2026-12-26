      *>--- conformance-case
      *> id: GR-12_4_5_12_4-4
      *> rules: [GR-12.4.5.12.4-4, 2014-GR-12.4.4.11.3-4,
      *>    SR-13.4.5.3-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.12.4 GR4 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKEYTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  REC-A.
           05 REC-KEY  PIC X(4).
           05 REC-DATA PIC X(6).
       01  REC-B.
           05 B-ID     PIC X(4).
           05 B-TEXT   PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-FS       PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "0002" TO B-ID
           MOVE "BANANA" TO B-TEXT
           WRITE REC-B
           MOVE "0001" TO B-ID
           MOVE "APPLES" TO B-TEXT
           WRITE REC-B
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "0002" TO REC-KEY
           READ IDXF KEY IS REC-KEY
           DISPLAY B-TEXT
           MOVE "0000" TO REC-KEY
           START IDXF KEY IS NOT LESS THAN REC-KEY
           READ IDXF NEXT RECORD
           DISPLAY REC-B
           READ IDXF NEXT RECORD
           DISPLAY REC-B
           CLOSE IDXF
           STOP RUN.
