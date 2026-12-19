      *>--- conformance-case
      *> id: SR-13_18_63_3-14
      *> rules: [SR-13.18.63.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR14 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP VALUE "ABCDE12345XY".
           05  FLD-A     PIC X(5).
           05  FLD-N     PIC 9(5) USAGE DISPLAY.
           05  FLD-C     PIC X(2).
       01  FLD-N-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           DISPLAY FLD-A
           MOVE FLD-N TO FLD-N-E
           DISPLAY FLD-N-E
           DISPLAY FLD-C
           DISPLAY GRP
           STOP RUN.
