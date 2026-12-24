      *>--- conformance-case
      *> id: 2014-FMT-14_9_26_1
      *> rules: [2014-FMT-14.9.26.1]
      *> accept: [2014]
      *> requires: [2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.26.1 (OPEN statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.26.1 - in the sharing-phrase WITH and OTHER are
      *> not underlined: optional words, omitted here. NO, ALL and
      *> READ ONLY are accepted and the file is opened (status 00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTOPEN.TMP" FILE STATUS IS FS
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SHARING NO F1
           DISPLAY "1 " FS
           MOVE "ABCD" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT SHARING ALL F1
           DISPLAY "2 " FS
           CLOSE F1
           OPEN INPUT SHARING READ ONLY F1
           DISPLAY "3 " FS
           READ F1 AT END DISPLAY "EMPTY" END-READ
           DISPLAY "4 " R1
           CLOSE F1
           STOP RUN.
