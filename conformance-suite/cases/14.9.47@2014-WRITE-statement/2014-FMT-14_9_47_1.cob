      *>--- conformance-case
      *> id: 2014-FMT-14_9_47_1
      *> rules: [2014-FMT-14.9.47.1]
      *> accept: [2014]
      *> requires: [2014-A.3-31, 2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.1 (WRITE statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF094.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1 LINAGE IS 3 LINES.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "aaaa" TO R1
           WRITE R1 BEFORE 1
           DISPLAY "1 " FS
           WRITE R1 BEFORE PAGE
           DISPLAY "2 " FS
           WRITE R1 BEFORE ADVANCING 1 LINE
               NOT EOP DISPLAY "3 NOT"
               EOP DISPLAY "3 EOP"
           END-WRITE
           WRITE R1 BEFORE 2
               EOP DISPLAY "4 EOP"
               NOT EOP DISPLAY "4 NOT"
           END-WRITE
           WRITE R1 AFTER PAGE
           DISPLAY "5 " FS
           CLOSE F1
           STOP RUN.
