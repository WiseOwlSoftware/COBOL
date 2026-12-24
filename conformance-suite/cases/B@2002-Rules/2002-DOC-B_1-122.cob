      *>--- conformance-case
      *> id: 2002-DOC-B_1-122
      *> rules: [2002-DOC-B.1-122]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2002-B.3-24, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:B.1 (Record locks (maximum number allowed for a file
      *> connector or run unit)). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "LOCKTST.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "FIRST" TO F-REC
           WRITE F-REC
           DISPLAY "WRITE " WS-STAT
           CLOSE F
           OPEN I-O SHARING WITH ALL OTHER F
           READ F
           DISPLAY "READ " WS-STAT
           MOVE "SECOND" TO F-REC
           REWRITE F-REC
           DISPLAY "REWRITE " WS-STAT
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY F-REC(1:6)
           CLOSE F
           STOP RUN.
