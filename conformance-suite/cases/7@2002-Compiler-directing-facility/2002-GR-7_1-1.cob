      *>--- conformance-case
      *> id: 2002-GR-7_1-1
      *> rules: [2002-GR-7.1-1]
      *> accept: [2002]
      *> files: [CPYTXT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1 GR1 (Compiler directing facility). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTEST.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE".
           COPY CPYTXT.
           DISPLAY "AFTER".
           STOP RUN.
