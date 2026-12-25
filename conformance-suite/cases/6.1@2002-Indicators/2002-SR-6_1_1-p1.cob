      *>--- conformance-case
      *> id: 2002-SR-6_1_1-p1
      *> rules: [2002-SR-6.1.1-p1, 2014-GR-6.2.1-T1.1,
      *>    2014-GR-6.2.1-T1.2, 2014-SR-6.3.6.1-p1, 2014-SR-6.2.1-p1,
      *>    2002-GR-6.1.1-T1.1, 2002-GR-6.1.1-T1.2, 2002-SR-6.2.6.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.1.1 p1 (Indicators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIXIND.
      * THIS IS A COMMENT LINE MARKED BY THE ASTERISK INDICATOR
       PROCEDURE DIVISION.
      *    DISPLAY "WRONG-STAR".
           DISPLAY "START".
      /    DISPLAY "WRONG-SLASH".
           DISPLAY "THE QUICK BROWN FOX JUMPS OVER THE LAZY DOG 12345678
      -    "9XYZ".
           DISPLAY "END".
           STOP RUN.
