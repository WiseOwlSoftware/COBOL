      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-6-legal
      *> rules: [2014-SR-12.4.4.5.2-6]
      *> accept: [2014]
      *> requires: [2014-A.3-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.5.2 SR6 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A6C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a6c.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS N1 N2
               COLLATING SEQUENCE OF AK IS NNAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 N1 PIC N.
          05 N2 PIC N.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "001" TO K
           MOVE N"B" TO N1
           MOVE N"1" TO N2
           WRITE R
           MOVE "002" TO K
           MOVE N"A" TO N1
           WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE N"  " TO N1 N2
           START F KEY IS > AK
           READ F NEXT
           DISPLAY K
           CLOSE F
           STOP RUN.
