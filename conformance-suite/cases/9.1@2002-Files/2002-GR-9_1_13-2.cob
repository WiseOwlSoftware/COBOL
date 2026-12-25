      *>--- conformance-case
      *> id: 2002-GR-9_1_13-2
      *> rules: [2002-GR-9.1.13-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.13 GR2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IDX-FILE.
       ERR-PARA.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "0001" TO IDX-KEY
           MOVE "FIRST" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "INVALID 1"
               NOT INVALID KEY DISPLAY "VALID 1"
           END-WRITE
           MOVE "0001" TO IDX-KEY
           MOVE "SECOND" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "INVALID 2"
               NOT INVALID KEY DISPLAY "VALID 2"
           END-WRITE
           DISPLAY "AFTER WRITE"
           CLOSE IDX-FILE
           STOP RUN.
