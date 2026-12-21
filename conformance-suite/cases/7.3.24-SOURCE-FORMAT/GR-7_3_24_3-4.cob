      *>--- conformance-case
      *> id: GR-7_3_24_3-4
      *> rules: [GR-7.3.24.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.24.3 GR4 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT FIXED
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SRCFMT.
000300 PROCEDURE DIVISION.
000350*THIS LINE IS A FIXED-FORM COMMENT LINE
000400     DISPLAY "FIXED FORM OK".
000500     STOP RUN.
