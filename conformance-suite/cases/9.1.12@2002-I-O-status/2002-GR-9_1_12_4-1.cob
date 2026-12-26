      *>--- conformance-case
      *> id: 2002-GR-9_1_12_4-1
      *> rules: [2002-GR-9.1.12.4-1, 2014-GR-9.1.12.4-1,
      *>    GR-9.1.13.5-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.4 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> The third WRITE repeats the key of the last record written:
      *> §2002:14.8.47.3 GR37 a) gives 21 when the value "is not greater
      *> than" that key. A compiler that asks for a smaller key gives
      *> the 22 of a duplicate key.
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
           MOVE "BBBB" TO IX-KEY
           WRITE IX-REC INVALID KEY DISPLAY "INVALID3" END-WRITE
           DISPLAY "S3=" WS-STAT
           CLOSE IXF
           STOP RUN.
