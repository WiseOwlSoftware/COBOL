      *>--- conformance-case
      *> id: 2014-FMT-14_9_47_1-2
      *> rules: [2014-FMT-14.9.47.1, 2014-SR-14.9.47.2-21]
      *> accept: [2014]
      *> requires: [2014-A.3-31, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.1 (WRITE statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF095.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "aaaa" TO R1
           WRITE R1 LOCK
           DISPLAY "1 " FS
           WRITE R1 NO LOCK
           DISPLAY "2 " FS
           WRITE R1 WITH NO LOCK
           DISPLAY "3 " FS
           WRITE R1 WITH LOCK
           DISPLAY "4 " FS
           WRITE R1 RETRY 2 TIMES LOCK
           DISPLAY "5 " FS
           WRITE R1 AFTER ADVANCING 1 LINE
               RETRY 2 TIMES WITH NO LOCK
           DISPLAY "6 " FS
           CLOSE F1
           STOP RUN.
