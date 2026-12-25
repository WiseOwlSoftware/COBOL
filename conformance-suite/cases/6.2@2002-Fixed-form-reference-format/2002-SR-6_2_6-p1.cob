      *>--- conformance-case
      *> id: 2002-SR-6_2_6-p1
      *> rules: [2002-SR-6.2.6-p1, 2014-SR-6.3.6-p1, SR-6.3.7.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:6.2.6 p1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMTTEST.
000300 PROCEDURE DIVISION.
000400* "unbalanced ' quote ~!@#$%^&{}[]|\<>? DISPLAY "BAD". END-
000500     DISPLAY "OK". *> ;:,.()=+-/ 'x "y  ~`@#$%^&
000600*>   DISPLAY "ALSO BAD".  {[<>]} |\ ? ! *> *
000700     STOP RUN.
