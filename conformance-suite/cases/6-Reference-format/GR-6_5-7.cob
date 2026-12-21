      *>--- conformance-case
      *> id: GR-6_5-7
      *> rules: [GR-6.5-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.5 GR7 (Reference format). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREETEST.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE LINE COPIED"
  DISPLAY "SECOND FREE LINE"
STOP RUN.
