      *>--- conformance-case
      *> id: 2002-GR-9_1_12_4-2-2
      *> rules: [2002-GR-9.1.12.4-2, 2014-GR-9.1.12.4-2,
      *>    2014-GR-9.1.7.3-p3, GR-9.1.13.5-2, 2002-GR-9.1.7.3-p3,
      *>    GR-9.1.7.4-p3, GR-14.9.35.4-5]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.4 GR2 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12.4 GR2 b) duplicate prime key, c) duplicate alternate key
      *> without DUPLICATES (WRITE and REWRITE), control: with DUPLICATES.
      *> IX-LAST is a second alternate key without DUPLICATES: a WRITE
      *> and a REWRITE that repeat only its value L001 give 22 as well.
      *> Fails if only the first of the alternate keys is looked at.
      *> The later texts have the same rule: §2014:9.1.12.4 GR2 and
      *> §2023:9.1.13.5 GR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "gr91242.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               ALTERNATE RECORD KEY IS IX-DUP WITH DUPLICATES
               ALTERNATE RECORD KEY IS IX-LAST
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-ALT  PIC X(4).
           05 IX-DUP  PIC X(4).
           05 IX-LAST PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "K001A001D001L001" TO IX-REC
           WRITE IX-REC
           DISPLAY "W1=" WS-STAT
           MOVE "K001A002D002L002" TO IX-REC
           WRITE IX-REC INVALID KEY DISPLAY "INV-PRIME" END-WRITE
           DISPLAY "W2=" WS-STAT
           MOVE "K002A001D002L002" TO IX-REC
           WRITE IX-REC INVALID KEY DISPLAY "INV-ALT" END-WRITE
           DISPLAY "W3=" WS-STAT
           MOVE "K002A002D001L002" TO IX-REC
           WRITE IX-REC
           DISPLAY "W4=" WS-STAT
           MOVE "K003A003D003L001" TO IX-REC
           WRITE IX-REC INVALID KEY DISPLAY "INV-LAST" END-WRITE
           DISPLAY "W5=" WS-STAT
           CLOSE IXF
           OPEN I-O IXF
           MOVE "K002A001D001L002" TO IX-REC
           REWRITE IX-REC INVALID KEY DISPLAY "INV-RW" END-REWRITE
           DISPLAY "R1=" WS-STAT
           MOVE "K002A002D001L001" TO IX-REC
           REWRITE IX-REC INVALID KEY DISPLAY "INV-RW2" END-REWRITE
           DISPLAY "R2=" WS-STAT
           CLOSE IXF
           STOP RUN.
