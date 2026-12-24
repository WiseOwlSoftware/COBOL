      *>--- conformance-case
      *> id: AR-15_63_3-1
      *> rules: [AR-15.63.3-1, 2014-RV-15.59.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.63.3 AR1 (MIN function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9 VALUE 7.
       01 N2 PIC 9 VALUE 3.
       01 N3 PIC 9 VALUE 9.
       01 R  PIC 9.
       01 A1 PIC X(5) VALUE "PEAR ".
       01 A2 PIC X(5) VALUE "APPLE".
       01 A3 PIC X(5) VALUE "ZEBRA".
       01 RA PIC X(5).
       01  R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION MIN(N1 N2 N3) TO R
           MOVE R TO R-E
           DISPLAY R-E
           MOVE FUNCTION MIN(A1 A2 A3) TO RA
           DISPLAY RA
           STOP RUN.
