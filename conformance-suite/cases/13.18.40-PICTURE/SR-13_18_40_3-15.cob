      *>--- conformance-case
      *> id: SR-13_18_40_3-15
      *> rules: [SR-13.18.40.3-15]
      *> accept: {from: 2023}
      *> requires: [A.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR15 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F-MIN  PIC +9E+99.
       01  F-MAX  PIC +9.9(35)E+99.
       PROCEDURE DIVISION.
           MOVE 7 TO F-MIN
           DISPLAY F-MIN
           MOVE 1.5 TO F-MAX
           DISPLAY F-MAX
           STOP RUN.
