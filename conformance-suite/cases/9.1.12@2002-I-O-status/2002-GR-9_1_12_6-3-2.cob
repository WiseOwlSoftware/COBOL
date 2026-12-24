      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-3-2
      *> rules: [2002-GR-9.1.12.6-3, 2014-GR-9.1.12.6-3]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-15, 2002-B.3-16, 2014-A.3-25, 2014-A.3-26]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR3 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12.6 GR3 DELETE limb: relative file, sequential access,
      *> DELETE not preceded by a successful READ -> 43; after READ -> 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D6C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "gr91263.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE "AAAA" TO RREC
           WRITE RREC
           MOVE "BBBB" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN I-O RFILE
           DELETE RFILE
           DISPLAY "NOREAD=" WS-STAT
           READ RFILE
           DELETE RFILE
           DISPLAY "AFTERREAD=" WS-STAT
           CLOSE RFILE
           STOP RUN.
