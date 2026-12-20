      *>--- conformance-case
      *> id: GR-7_3_24_3-2
      *> rules: [GR-7.3.24.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.24.3 GR2 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DFLTFMT.
000300 PROCEDURE DIVISION.
000400* A COMMENT LINE: INDICATOR AREA IS COLUMN 7 IN FIXED FORM
000500     DISPLAY "FIXED"                                              "FREE"
000600     STOP RUN.
