      *>--- conformance-case
      *> id: FMT-7_3_21_2
      *> rules: [FMT-7.3.21.2,
      *>    2014-FMT-7.3.18.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.21.2 (PROPAGATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 >>PROPAGATE
000200 >>PROPAGATE ON
000300 >>PROPAGATE OFF
000400 IDENTIFICATION DIVISION.
000500 PROGRAM-ID. PROPTEST.
000600 DATA DIVISION.
000700 WORKING-STORAGE SECTION.
000800 01 WS-MSG PIC X(12) VALUE "PROPAGATE OK".
000900 PROCEDURE DIVISION.
001000     DISPLAY WS-MSG
001100     STOP RUN.
