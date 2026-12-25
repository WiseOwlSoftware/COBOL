      *>--- conformance-case
      *> id: 2002-RV-15_23_2-1
      *> rules: [2002-RV-15.23.2-1, 2014-RV-15.25.2-1, 2014-FMT-15.25.1,
      *>    2002-FMT-15.23.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.23.2 RV1 (EXCEPTION-FILE function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFILE.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION EXCEPTION-FILE.
           STOP RUN.
