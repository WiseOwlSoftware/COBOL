      *>--- conformance-case
      *> id: GR-7_3_13_4-6
      *> rules: [GR-7.3.13.4-6, 2014-FMT-7.3.10.1, 2014-GR-7.3.10.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.4 GR6 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EVALDIR.
000300 >>DEFINE MYVAR AS 1
000400 PROCEDURE DIVISION.
000500     DISPLAY "START"
000600 >>EVALUATE TRUE
000700 >>WHEN MYVAR = 2
000800     DISPLAY "TWO"
000900 >>WHEN MYVAR = 3
001000     DISPLAY "THREE"
001100 >>END-EVALUATE
001200     DISPLAY "END"
001300     STOP RUN.
