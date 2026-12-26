      *>--- conformance-case
      *> id: 2002-GR-6_4-10
      *> rules: [2002-GR-6.4-10, 2014-GR-6.5-6, 2014-GR-6.5-9,
      *>    2014-GR-6.5-p2, 2002-GR-6.4-7, 2002-GR-6.4-p2,
      *>    2002-SR-6.2.4-p2, 2014-SR-6.3.4-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.4 GR10 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONTIN.
000300 PROCEDURE DIVISION.
000400     DIS
000500-        PL
000600-        AY "OK".
000700     STOP RUN.
