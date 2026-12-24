      *>--- conformance-case
      *> id: 2002-GR-9_1_12_4-1-2
      *> rules: [2002-GR-9.1.12.4-1, 2014-GR-9.1.12.4-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.4 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12.4 GR1 limb 1: prime key changed between READ and REWRITE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "gr91241.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "AAAA" TO IX-KEY
           MOVE "DATA" TO IX-DATA
           WRITE IX-REC
           CLOSE IXF
           OPEN I-O IXF
           READ IXF
           MOVE "DAT2" TO IX-DATA
           REWRITE IX-REC INVALID KEY DISPLAY "INV-A" END-REWRITE
           DISPLAY "SAMEKEY=" WS-STAT
           CLOSE IXF
           OPEN I-O IXF
           READ IXF
           MOVE "BBBB" TO IX-KEY
           REWRITE IX-REC INVALID KEY DISPLAY "INV-B" END-REWRITE
           DISPLAY "CHGKEY=" WS-STAT
           CLOSE IXF
           STOP RUN.
