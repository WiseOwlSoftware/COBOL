      *>--- conformance-case
      *> id: 2002-GR-6_4-4
      *> rules: [2002-GR-6.4-4, 2014-GR-6.5-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.4 GR4 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOATCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(12) VALUE "HELLO, "-
           "WORLD".
       PROCEDURE DIVISION.
           DISPLAY "[" WS-TEXT "]"
           DISPLAY "ABC"-
               "DEF"
           STOP RUN.
