      *>--- conformance-case
      *> id: GR-7_2_3_4-12
      *> rules: [GR-7.2.3.4-12, 2014-SR-7.2.2.2-1, SR-7.2.3.3-1,
      *>    2014-GR-7.2.2.3-13]
      *> accept: {from: 2014}
      *> files: [LVL1.cpy, LVL2.cpy, LVL3.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR12 (COPY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NESTCPY.
000300 PROCEDURE DIVISION.
000400     DISPLAY "START".
000500     COPY LVL1.
000600     DISPLAY "END".
000700     STOP RUN.
