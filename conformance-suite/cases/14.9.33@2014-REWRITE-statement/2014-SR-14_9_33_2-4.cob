      *>--- conformance-case
      *> id: 2014-SR-14_9_33_2-4
      *> rules: [2014-SR-14.9.33.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.2 SR4 (REWRITE statement). A refusal: the rule
      *> forbids line 24 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5993 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW4A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RW4A.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "OLD1" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           MOVE "NEW1" TO R
           REWRITE R WITH LOCK
           DISPLAY FS
           CLOSE F
           STOP RUN.
