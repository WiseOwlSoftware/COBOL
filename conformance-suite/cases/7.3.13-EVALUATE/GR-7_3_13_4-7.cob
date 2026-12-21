      *>--- conformance-case
      *> id: GR-7_3_13_4-7
      *> rules: [GR-7.3.13.4-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.4 GR7 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EVDIR.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     >>EVALUATE "AB"
000600     >>WHEN "AB "
000700     DISPLAY "PADDED"
000800     >>WHEN "ab"
000900     DISPLAY "CASELESS"
001000     >>WHEN "AB"
001100     DISPLAY "EXACT"
001200     >>WHEN OTHER
001300     DISPLAY "NONE"
001400     >>END-EVALUATE
001500     >>EVALUATE "X"
001600     >>WHEN "X "
001700     DISPLAY "X-PADDED"
001800     >>WHEN OTHER
001900     DISPLAY "X-OTHER"
002000     >>END-EVALUATE
002100     STOP RUN.
