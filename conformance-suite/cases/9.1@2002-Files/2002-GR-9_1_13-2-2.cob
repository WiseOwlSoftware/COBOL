      *>--- conformance-case
      *> id: 2002-GR-9_1_13-2-2
      *> rules: [2002-GR-9.1.13-2, 2014-GR-9.1.13-3, 2014-GR-9.1.13-2,
      *>    2014-GR-9.1.12-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.13 GR2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-I-O-INVALID-KEY CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECINV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "ECINV.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-INVALID-KEY FILE IX.
       ERR-PARA.
           DISPLAY "USE-EC " ST.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX
           MOVE "0001" TO IX-KEY
           MOVE "FIRST" TO IX-DATA
           WRITE IX-REC
           DISPLAY "W1 " ST
           MOVE "0001" TO IX-KEY
           MOVE "FIRST" TO IX-DATA
           WRITE IX-REC
               INVALID KEY DISPLAY "INVALID-KEY-PHRASE"
               NOT INVALID KEY DISPLAY "NOT-INVALID"
           END-WRITE
           DISPLAY "W2 " ST
           WRITE IX-REC
           DISPLAY "W3 " ST
           CLOSE IX
           STOP RUN.
