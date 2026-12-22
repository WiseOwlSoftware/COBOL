      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-2-2
      *> rules: [2002-GR-9.1.12.5-2, 2014-GR-9.1.12.5-2,
      *>    2014-GR-12.4.4.3-3, 2014-GR-12.4.4.3-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.5 GR2 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P31TO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "gr91252a.dat" USING WS-NAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE.
       01  DATA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(8) VALUE SPACES.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DATA-FILE
           DISPLAY "BLANK=" WS-STAT
           CLOSE DATA-FILE
           MOVE "gr91252b.dat" TO WS-NAME
           OPEN OUTPUT DATA-FILE
           DISPLAY "NAMED=" WS-STAT
           CLOSE DATA-FILE
           STOP RUN.
