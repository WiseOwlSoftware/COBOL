      *>--- conformance-case
      *> id: 2014-SR-14_9_33_2-2-2
      *> rules: [2014-SR-14.9.33.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.2 SR2 (REWRITE statement). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1720 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW2B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rw2b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE R
               NOT INVALID KEY DISPLAY "X"
           END-REWRITE
           CLOSE F
           STOP RUN.
