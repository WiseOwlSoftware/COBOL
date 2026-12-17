      *>--- conformance-case
      *> id: 2002-FMT-7_2_1
      *> rules: [2002-FMT-7.2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.1 (Compiler directives). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>SOURCE FORMAT IS FIXED
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIRTEST.
       PROCEDURE DIVISION.
           DISPLAY "DIRECTIVE OK".
           STOP RUN.
