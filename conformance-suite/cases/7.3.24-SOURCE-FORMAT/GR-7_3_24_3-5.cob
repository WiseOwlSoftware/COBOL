      *>--- conformance-case
      *> id: GR-7_3_24_3-5
      *> rules: [GR-7.3.24.3-5]
      *> accept: {from: 2023}
      *> files: [LIBFREE.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.24.3 GR5 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SRCFMT.
000300 PROCEDURE DIVISION.
000400     DISPLAY "BEFORE".
000500     COPY LIBFREE.
000600     DISPLAY "AFTER".
000700     STOP RUN.
