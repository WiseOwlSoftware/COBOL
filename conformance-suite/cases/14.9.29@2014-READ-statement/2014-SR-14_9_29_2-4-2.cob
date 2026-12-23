      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-4-2
      *> rules: [2014-SR-14.9.29.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.29.2 SR4 (READ statement). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5993 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4AUTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sr4.dat" LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "ABCD" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           READ F WITH NO LOCK
               NOT AT END DISPLAY R
           END-READ
           CLOSE F
           STOP RUN.
