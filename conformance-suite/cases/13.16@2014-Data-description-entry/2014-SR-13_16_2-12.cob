      *>--- conformance-case
      *> id: 2014-SR-13_16_2-12
      *> rules: [2014-SR-13.16.2-12]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR12 (Data description entry). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12CR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  F PIC X(2) VALUE "AB".
       01  C CONSTANT RECORD SAME AS T.
       01  C-E PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE C TO C-E
           DISPLAY "[" C-E "]".
           STOP RUN.
