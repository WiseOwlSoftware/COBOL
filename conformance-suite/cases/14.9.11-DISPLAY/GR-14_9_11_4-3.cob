      *>--- conformance-case
      *> id: GR-14_9_11_4-3
      *> rules: [GR-14.9.11.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.11.4 GR3 (DISPLAY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGDISP.
       PROCEDURE DIVISION.
           DISPLAY "A" ZERO "B".
           DISPLAY "[" SPACE "]".
           DISPLAY "<" ALL "XY" ">".
           DISPLAY "Q" QUOTE "Q".
           STOP RUN.
