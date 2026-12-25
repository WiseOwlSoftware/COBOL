      *>--- conformance-case
      *> id: GR-7_3_24_3-5
      *> rules: [GR-7.3.24.3-5, 2014-GR-7.3.19.2-5,
      *>    2002-GR-7.2.18.2-5]
      *> accept: {from: 2002}
      *> files: [LIBFREE.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.24.3 GR5 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The library text has two SOURCE FORMAT directives: "the
      *> specified format shall be in effect until another SOURCE
      *> FORMAT directive is encountered" (GR5). The comment line and
      *> the sequence number after the second are of fixed form only.
      *> Fails if the format of the first directive holds for the whole
      *> library text, or if the last one stays after it.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SRCFMT.
000300 PROCEDURE DIVISION.
000400     DISPLAY "BEFORE".
000500     COPY LIBFREE.
000600     DISPLAY "AFTER".
000700     STOP RUN.
