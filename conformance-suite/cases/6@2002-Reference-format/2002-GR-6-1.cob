      *>--- conformance-case
      *> id: 2002-GR-6-1
      *> rules: [2002-GR-6-1, 2014-GR-6.1-1, 2014-SR-6.3-p3,
      *>    2002-SR-6.2-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6 GR1 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REFFMT.
000300 PROCEDURE DIVISION.
000400     DISPLAY "FIXED FORM OK".
000500     STOP RUN.
