      *>--- conformance-case
      *> id: 2014-SR-6_4_1-p2
      *> rules: [2014-SR-6.4.1-p2, 2002-SR-6.3.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:6.4.1 p2 (Free-form reference format). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. D02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(8) VALUE B"1100"-
    "0011".
01 H PIC 1(8) VALUE BX"A"-
    "5".
01 X PIC X(8).
PROCEDURE DIVISION.
    MOVE B TO X
    DISPLAY X
    MOVE H TO X
    DISPLAY X
STOP RUN.
