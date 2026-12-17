      *>--- conformance-case
      *> id: 2002-GR-9_1_12_4-1
      *> rules: [2002-GR-9.1.12.4-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.4 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IXFILE"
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
           MOVE "BBBB" TO IX-KEY
           MOVE "DATA" TO IX-DATA
           WRITE IX-REC INVALID KEY DISPLAY "INVALID1" END-WRITE
           DISPLAY "S1=" WS-STAT
           MOVE "AAAA" TO IX-KEY
           WRITE IX-REC INVALID KEY DISPLAY "INVALID2" END-WRITE
           DISPLAY "S2=" WS-STAT
           CLOSE IXF
           STOP RUN.
