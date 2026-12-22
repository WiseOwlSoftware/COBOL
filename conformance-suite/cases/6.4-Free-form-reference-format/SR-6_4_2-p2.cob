      *>--- conformance-case
      *> id: SR-6_4_2-p2
      *> rules: [SR-6.4.2-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.4.2 (Free-form reference format). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-01 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. BOOLCONT.
PROCEDURE DIVISION.
    DISPLAY B"01"-
        "11".
    DISPLAY X"4"-
        "1".
    STOP RUN.
