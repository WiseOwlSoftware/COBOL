      *>--- conformance-case
      *> id: GR-13_18_49_4-5
      *> rules: [GR-13.18.49.4-5, 2014-FMT-13.16.1,
      *>    2014-GR-13.18.49.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.4 GR5 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G SIGN IS LEADING SEPARATE CHARACTER.
           05  X PIC S9(3).
       01  W.
           05  Y SAME AS X.
       PROCEDURE DIVISION.
           MOVE -12 TO Y
           DISPLAY W
           MOVE 345 TO Y
           DISPLAY W
           STOP RUN.
