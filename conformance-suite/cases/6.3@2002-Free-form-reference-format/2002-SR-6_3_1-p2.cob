      *>--- conformance-case
      *> id: 2002-SR-6_3_1-p2
      *> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4-p1, 2014-SR-6.4.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.1 p2 (Free-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. CONTFREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-LIT PIC X(10) VALUE "ABCDE"-
      "FGHIJ".
PROCEDURE DIVISION.
    DISPLAY WS-LIT
    DISPLAY "HELLO "-   
        "WORLD"
    DISPLAY "[A"-
    " B]"
    STOP RUN.
