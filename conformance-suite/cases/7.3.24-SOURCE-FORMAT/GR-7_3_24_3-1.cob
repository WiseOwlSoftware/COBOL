      *>--- conformance-case
      *> id: GR-7_3_24_3-1
      *> rules: [GR-7.3.24.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.24.3 GR1 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SRCFMT.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "FIXED ONE".
000600 >>SOURCE FORMAT IS FREE
DISPLAY "FREE TWO". *> starts in column 1, legal only in free form
>>SOURCE FORMAT IS FIXED
000900     DISPLAY "FIXED THREE".
001000     STOP RUN.
