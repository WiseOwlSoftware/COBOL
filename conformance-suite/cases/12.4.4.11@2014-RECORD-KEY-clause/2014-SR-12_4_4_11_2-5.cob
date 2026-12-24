      *>--- conformance-case
      *> id: 2014-SR-12_4_4_11_2-5
      *> rules: [2014-SR-12.4.4.11.2-5]
      *> accept: [2014]
      *> requires: [2014-A.3-34, 2014-A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.11.2 SR5 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D151.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D151.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS A B
               COLLATING SEQUENCE IS REV
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 B PIC X.
           05 A PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "1A" TO R  WRITE R
           MOVE "2M" TO R  WRITE R
           MOVE "3Z" TO R  WRITE R
           CLOSE F
           OPEN INPUT F
           PERFORM 3 TIMES
               READ F NEXT RECORD
               DISPLAY "P " R
           END-PERFORM
           CLOSE F
           STOP RUN.
