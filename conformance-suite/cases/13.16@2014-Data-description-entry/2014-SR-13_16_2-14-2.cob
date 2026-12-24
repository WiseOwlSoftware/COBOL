      *>--- conformance-case
      *> id: 2014-SR-13_16_2-14-2
      *> rules: [2014-SR-13.16.2-14]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR14 (Data description entry). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR14TYPEWITH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF PIC X(3).
       01  F PIC 9 VALUE 1.
       01  R.
           05  A TYPE T PRESENT WHEN F = 1.
           05  B PIC X VALUE "Z".
       01  A-E PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABC" TO A.
           MOVE A TO A-E
           DISPLAY "[" A-E B "]".
           STOP RUN.
