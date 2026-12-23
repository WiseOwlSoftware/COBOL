      *>--- conformance-case
      *> id: 2014-SR-14_9_33_2-7
      *> rules: [2014-SR-14.9.33.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.2 SR7 (REWRITE statement). A refusal: the rule
      *> forbids line 22 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1914 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW7A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RW7A.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "OLDOLDOL" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE FILE F
               FROM FUNCTION BOOLEAN-OF-INTEGER(5 8)
           DISPLAY FS
           CLOSE F
           STOP RUN.
