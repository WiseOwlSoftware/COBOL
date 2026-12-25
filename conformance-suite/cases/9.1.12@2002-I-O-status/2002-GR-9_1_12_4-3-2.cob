      *>--- conformance-case
      *> id: 2002-GR-9_1_12_4-3-2
      *> rules: [2002-GR-9.1.12.4-3, 2014-GR-9.1.12.4-3, GR-9.1.13.5-3, 2002-GR-14.8.37.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.4 GR3 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12.4 GR3 b) random READ on an absent optional file,
      *> b) START on an absent optional file, c) START with an invalid key
      *> length, d) START on an empty sequential file.
      *> The later texts have the same rule: §2014:9.1.12.4 GR3 and
      *> §2023:9.1.13.5 GR3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL RLF ASSIGN TO "gr91243n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK
               FILE STATUS IS ST-R.
           SELECT IXF ASSIGN TO "gr91243i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST-I.
           SELECT SF ASSIGN TO "gr91243s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-S.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RLF-REC PIC X(4).
       FD  IXF.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(4).
       FD  SF.
       01  SF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-RK  PIC 9(4).
       01  ST-R   PIC XX.
       01  ST-I   PIC XX.
       01  ST-S   PIC XX.
       01  WS-N   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT RLF
           DISPLAY "OPEN-RLF=" ST-R
           MOVE 1 TO WS-RK
           READ RLF INVALID KEY DISPLAY "INV-READ" END-READ
           DISPLAY "READ-RLF=" ST-R
           START RLF INVALID KEY DISPLAY "INV-START" END-START
           DISPLAY "START-RLF=" ST-R
           CLOSE RLF
           OPEN OUTPUT IXF
           MOVE "AAAA" TO IX-KEY
           MOVE "DATA" TO IX-DATA
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "AAAA" TO IX-KEY
           START IXF KEY = IX-KEY WITH LENGTH WS-N
               INVALID KEY DISPLAY "INV-LEN0" END-START
           DISPLAY "LEN0=" ST-I
           START IXF KEY = IX-KEY WITH LENGTH 5
               INVALID KEY DISPLAY "INV-LEN5" END-START
           DISPLAY "LEN5=" ST-I
           START IXF KEY = IX-KEY WITH LENGTH 4
               INVALID KEY DISPLAY "INV-LEN4" END-START
           DISPLAY "LEN4=" ST-I
           CLOSE IXF
           OPEN OUTPUT SF
           CLOSE SF
           OPEN INPUT SF
           START SF FIRST INVALID KEY DISPLAY "INV-SEQ" END-START
           DISPLAY "SEQ=" ST-S
           CLOSE SF
           STOP RUN.
