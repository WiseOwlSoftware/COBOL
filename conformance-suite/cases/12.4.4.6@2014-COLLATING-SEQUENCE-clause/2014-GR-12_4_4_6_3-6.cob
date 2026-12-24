      *>--- conformance-case
      *> id: 2014-GR-12_4_4_6_3-6
      *> rules: [2014-GR-12.4.4.6.3-6]
      *> accept: [2014]
      *> requires: [2014-A.3-34, 2014-A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.6.3 GR6 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D46.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d46.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS A B
               ALTERNATE RECORD KEY IS AK SOURCE IS C D
               COLLATING SEQUENCE OF PK AK IS REV
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 A PIC X.
           05 B PIC X.
           05 C PIC X.
           05 D PIC X.
           05 T PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAMM1" TO R  WRITE R
           MOVE "MMZZ2" TO R  WRITE R
           MOVE "ZZAA3" TO R  WRITE R
           CLOSE F
           OPEN INPUT F
           PERFORM 3 TIMES
               READ F NEXT RECORD
               DISPLAY "P " T
           END-PERFORM
           MOVE "Z" TO C
           MOVE "Z" TO D
           START F KEY IS NOT LESS THAN AK
           PERFORM 3 TIMES
               READ F NEXT RECORD
               DISPLAY "A " T
           END-PERFORM
           CLOSE F
           STOP RUN.
