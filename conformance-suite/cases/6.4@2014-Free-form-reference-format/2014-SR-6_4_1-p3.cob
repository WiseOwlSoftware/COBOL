      *>--- conformance-case
      *> id: 2014-SR-6_4_1-p3
      *> rules: [2014-SR-6.4.1-p3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:6.4.1 p3 (Free-form reference format). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. D03.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(5) VALUE "AB"""-
    "CD".
PROCEDURE DIVISION.
    DISPLAY X
STOP RUN.
