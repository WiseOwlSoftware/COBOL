      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-14
      *> rules: [2002-GR-12.2.6.3-14, 2014-GR-12.3.6.3-14]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.3 GR14 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR14 a: "The character written in numeric literals to represent
      *> the decimal separator shall be the comma." The third literal is
      *> a floating-point one: 1,5E+1 is 15. Fails if the comma is the
      *> decimal separator of fixed-point literals only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPCOMMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5)V99.
       01 E PIC ZZ.ZZ9,99.
       PROCEDURE DIVISION.
           MOVE 12345,67 TO N
           MOVE N TO E
           DISPLAY "[" E "]"
           MOVE 7,5 TO N
           MOVE N TO E
           DISPLAY "[" E "]"
           MOVE 1,5E+1 TO N
           MOVE N TO E
           DISPLAY "[" E "]"
           STOP RUN.
