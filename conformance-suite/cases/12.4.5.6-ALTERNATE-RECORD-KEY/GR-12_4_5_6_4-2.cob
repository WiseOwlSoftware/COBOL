      *>--- conformance-case
      *> id: GR-12_4_5_6_4-2
      *> rules: [GR-12.4.5.6.4-2, GR-9.1.7.4-p4, 2014-FMT-12.4.4.1,
      *>    2014-GR-12.4.4.5.3-2, DOC-A.3-40, FMT-12.4.5.1,
      *>    FMT-12.4.5.7.2, GR-9.1.7.4-p1, 2014-GR-9.1.7.3-p1,
      *>    2014-GR-9.1.7.3-p4]
      *> accept: {from: 2014}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.4 GR2 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:12.4.5.6.4 GR2) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX ASSIGN TO "SPLITIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-ID
               ALTERNATE RECORD KEY IS ALT-KEY SOURCE IS F-B F-A
               COLLATING SEQUENCE IS STD1
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX.
       01  REC.
           05 R-ID PIC X.
           05 F-A  PIC X.
           05 F-B  PIC X.
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX
           MOVE "1" TO R-ID MOVE "A" TO F-A MOVE "Z" TO F-B
           WRITE REC
           MOVE "2" TO R-ID MOVE "Z" TO F-A MOVE "A" TO F-B
           WRITE REC
           MOVE "3" TO R-ID MOVE "M" TO F-A MOVE "M" TO F-B
           WRITE REC
           CLOSE IDX
           OPEN INPUT IDX
           MOVE SPACE TO F-A
           MOVE SPACE TO F-B
           START IDX KEY IS NOT LESS THAN ALT-KEY
           READ IDX NEXT RECORD
           DISPLAY R-ID
           READ IDX NEXT RECORD
           DISPLAY R-ID
           READ IDX NEXT RECORD
           DISPLAY R-ID
           CLOSE IDX
           STOP RUN.
