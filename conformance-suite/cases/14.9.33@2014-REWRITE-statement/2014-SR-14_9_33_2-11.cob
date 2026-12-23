      *>--- conformance-case
      *> id: 2014-SR-14_9_33_2-11
      *> rules: [2014-SR-14.9.33.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.2 SR11 (REWRITE statement). A refusal: the rule
      *> forbids line 27 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7352 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWBA.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 T TYPEDEF STRONG.
          05 TA PIC X(2).
          05 TB USAGE OBJECT REFERENCE.
       01 G TYPE T.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "OLDOLDOLDO" TO R
           WRITE R
           CLOSE F
           MOVE "NW" TO TA OF G
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE FILE F FROM G
           DISPLAY FS
           CLOSE F
           STOP RUN.
