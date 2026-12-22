      *>--- conformance-case
      *> id: 2002-SR-6_2_4-1-2
      *> rules: [2002-SR-6.2.4-1, 2014-GR-6.5-6, 2014-SR-6.3.4-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.4 SR1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(45) VALUE B"11111111111111111111111111111111111111111
      -    "0101".
       PROCEDURE DIVISION.
           DISPLAY B1.
           STOP RUN.
