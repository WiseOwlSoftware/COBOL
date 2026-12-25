      *>--- conformance-case
      *> id: GR-12_3_7_4-9
      *> rules: [GR-12.3.7.4-9, GR-12.3.7.1-p1, GR-12.1-p1,
      *>    GR-12.3.1-p1, GR-12.3.6.1-p1, GR-8.1.4-p1,
      *>    2014-GR-12.3.6.3-9, 2014-FMT-12.3.6.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR9 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> R, Q and S have the lowest position, and "the first character
      *> specified is associated with the figurative constant
      *> LOW-VALUE": R. Fails if it is the lowest of the three in the
      *> native sequence, Q, or the last specified, S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWVAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS "R" ALSO "Q" ALSO "S" "P".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X.
       PROCEDURE DIVISION.
           MOVE LOW-VALUE TO WS-X
           DISPLAY WS-X
           STOP RUN.
