      *>--- conformance-case
      *> id: 2014-FMT-12_4_4_6_1
      *> rules: [2014-FMT-12.4.4.6.1]
      *> accept: [2014]
      *> requires: [2014-A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.6.1 (COLLATING SEQUENCE clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "Z" "A"
           ALPHABET NL FOR NATIONAL IS UCS-4.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "cs_natfirst.dat" ORGANIZATION INDEXED
           ACCESS SEQUENTIAL
           RECORD KEY K
           COLLATING SEQUENCE FOR NATIONAL IS NL
             FOR ALPHANUMERIC IS AL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R. 05 K PIC X.
       PROCEDURE DIVISION.
           OPEN OUTPUT F.
           MOVE "Z" TO K. WRITE R.
           MOVE "A" TO K. WRITE R.
           CLOSE F.
           OPEN INPUT F.
           READ F NEXT. DISPLAY K.
           CLOSE F.
           STOP RUN.
