      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-24
      *> rules: [2002-GR-14.8.26.3-24, 2014-GR-14.9.26.3-24,
      *>    2014-GR-14.9.6.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.3 GR24 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCK38.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCK38.DAT"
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
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       F1-ERR-P.
           DISPLAY WS-STAT
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           DISPLAY WS-STAT
           CLOSE F1 WITH LOCK
           DISPLAY WS-STAT
           OPEN OUTPUT F1
           DISPLAY "OPENED AGAIN"
           STOP RUN.
