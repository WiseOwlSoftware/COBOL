      *>--- conformance-case
      *> id: GR-13_18_58_4-2
      *> rules: [GR-13.18.58.4-2, 2014-GR-13.18.58.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.58.4 GR2 (TYPEDEF clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDSTOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-NUM TYPEDEF PIC 9(3).
       01  A TYPE T-NUM.
       01  B TYPE T-NUM.
       01  G.
           05  X TYPE T-NUM.
           05  Y TYPE T-NUM.
       01  L PIC 99.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 5 TO A
           MOVE 7 TO B
           DISPLAY A
           DISPLAY B
           MOVE 12 TO X
           MOVE 34 TO Y
           DISPLAY G
           COMPUTE L = FUNCTION LENGTH(G)
           MOVE L TO L-E
           DISPLAY L-E
           STOP RUN.
