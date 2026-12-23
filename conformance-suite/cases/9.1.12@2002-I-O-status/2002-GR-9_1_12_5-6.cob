      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-6
      *> rules: [2002-GR-9.1.12.5-6, 2014-GR-9.1.12.5-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.5 GR6 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKTST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           DISPLAY WS-STAT
           CLOSE F1 WITH LOCK
           DISPLAY WS-STAT
           OPEN INPUT F1
           DISPLAY WS-STAT
           STOP RUN.
