      *>--- conformance-case
      *> id: GR-6_5-1
      *> rules: [GR-6.5-1, 2014-GR-6.5-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:6.5 GR1 (Reference format). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCFMT.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE OK"
>>SOURCE FORMAT IS FIXED
           DISPLAY "FIXED OK"
           STOP RUN.
