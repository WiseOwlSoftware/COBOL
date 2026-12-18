      *>--- conformance-case
      *> id: 2002-GR-12-p1
      *> rules: [2002-GR-12-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12 p1 (Environment division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENVDIV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ENVCOMP.
       OBJECT-COMPUTER. ENVCOMP.
       PROCEDURE DIVISION.
           DISPLAY "CONFIGURED"
           STOP RUN.
