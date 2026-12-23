      *>--- conformance-case
      *> id: 2002-SR-6_2_4-2
      *> rules: [2002-SR-6.2.4-2, 2014-SR-6.3.4-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.4 SR2 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FLTCONT.
000300 PROCEDURE DIVISION.
000400     DISPLAY "ABC"-
000500         "DEF"
000600     STOP RUN.
