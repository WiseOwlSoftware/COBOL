      *>--- conformance-case
      *> id: 2014-FMT-13_18_43_1-legal
      *> rules: [2014-FMT-13.18.43.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.43.1 (RECORD clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r45 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD K1.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 K1 CONSTANT AS 10.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "ABCDEFGHIJ" TO R.
           WRITE R.
           CLOSE F.
           MOVE SPACES TO R.
           OPEN INPUT F.
           READ F.
           DISPLAY R.
           CLOSE F.
           STOP RUN.
