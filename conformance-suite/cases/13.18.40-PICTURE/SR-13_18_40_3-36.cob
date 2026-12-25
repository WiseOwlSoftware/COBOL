      *>--- conformance-case
      *> id: SR-13_18_40_3-36
      *> rules: [SR-13.18.40.3-25, SR-13.18.40.3-26, SR-13.18.40.3-29]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR25, SR26 and SR29. An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURRPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E-PLUS     PIC ++++9.99.
       01 E-CURR     PIC $$$9.99.
       01 E-FIX      PIC +9.99.
       01 E-FIXC     PIC $9.99.
       PROCEDURE DIVISION.
           MOVE 12.5 TO E-PLUS
           DISPLAY "[" E-PLUS "]"
           MOVE 5 TO E-CURR
           DISPLAY "[" E-CURR "]"
           MOVE -7 TO E-FIX
           DISPLAY "[" E-FIX "]"
           MOVE 3.25 TO E-FIXC
           DISPLAY "[" E-FIXC "]"
           STOP RUN.
