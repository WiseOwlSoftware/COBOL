      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-7-legal
      *> rules: [2014-SR-12.4.4.6.2-7]
      *> accept: [2014]
      *> requires: [2014-A.3-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.6.2 SR7 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C7C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c7c.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS RK SOURCE IS K
               COLLATING SEQUENCE OF RK IS NNAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC N(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE N"AAA" TO K
           MOVE "one" TO D
           WRITE R
           MOVE N"BBB" TO K
           MOVE "two" TO D
           WRITE R
           CLOSE F
           OPEN INPUT F
           READ F NEXT
           DISPLAY D
           CLOSE F
           STOP RUN.
