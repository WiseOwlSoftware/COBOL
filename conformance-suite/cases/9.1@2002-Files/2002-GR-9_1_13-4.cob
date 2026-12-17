      *>--- conformance-case
      *> id: 2002-GR-9_1_13-4
      *> rules: [2002-GR-9.1.13-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.13 GR4 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IKTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IKTEST.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "0001" TO IX-KEY
           MOVE "FIRST" TO IX-DATA
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "0002" TO IX-KEY
           READ IXF
               NOT INVALID KEY DISPLAY "NOT INVALID"
           END-READ
           DISPLAY "AFTER READ " WS-STAT
           CLOSE IXF
           STOP RUN.
