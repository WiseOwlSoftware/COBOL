      *>--- conformance-case
      *> id: 2014-FMT-14_9_47_1-5
      *> rules: [2014-FMT-14.9.47.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.1 (WRITE statement). A refusal: the rule forbids
      *> line 21 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF099.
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
           WRITE R1 WITH LOCK AFTER ADVANCING 1 LINE
           DISPLAY "1 " FS
           CLOSE F1
           STOP RUN.
