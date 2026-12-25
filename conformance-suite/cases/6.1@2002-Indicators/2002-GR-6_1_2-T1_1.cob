      *>--- conformance-case
      *> id: 2002-GR-6_1_2-T1_1
      *> rules: [2002-GR-6.1.2-T1.1, 2014-GR-6.2.2-T1.1,
      *>    2002-SR-6.2.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.1.2 Table 1 row 1 (Indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. T1.
000300 PROCEDURE DIVISION.
000400     *> DISPLAY "BAD".
000500     DISPLAY "A" *> DISPLAY "B"
000600     DISPLAY "C".
000700     STOP RUN.
