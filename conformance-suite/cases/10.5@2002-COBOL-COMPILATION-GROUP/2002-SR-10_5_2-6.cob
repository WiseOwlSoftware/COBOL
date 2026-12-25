      *>--- conformance-case
      *> id: 2002-SR-10_5_2-6
      *> rules: [2002-SR-10.5.2-6, 2014-SR-10.6.2-5, 2002-GR-10-p1,
      *>    2014-GR-10.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:10.5.2 SR6 (COBOL compilation group). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FIXED
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRTEST.
       PROCEDURE DIVISION.
           DISPLAY "DIRECTIVE OK".
           STOP RUN.
