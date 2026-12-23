      *>--- conformance-case
      *> id: 2014-SR-14_9_33_2-6-3
      *> rules: [2014-SR-14.9.33.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.2 SR6 (REWRITE statement). A refusal: the rule
      *> forbids line 26 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7353 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW6A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RW6A.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC 1(8) BIT.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 I PIC 9 VALUE 2.
       01 T.
          05 B PIC 1(8) BIT OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN.
           MOVE B"10100101" TO B(2)
           OPEN OUTPUT F
           MOVE B"11111111" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE FILE F FROM B(2)(1 ** 1:8)
           DISPLAY FS
           CLOSE F
           STOP RUN.
