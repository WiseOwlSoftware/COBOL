      *>--- conformance-case
      *> id: SR-13_18_63_3-13
      *> rules: [SR-13.18.63.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR13 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP VALUE "ABC123".
          05 A PIC X(3).
          05 N PIC 9(3).
       01 G2 VALUE ALL "*".
          05 S PIC X(4).
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY A
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY S
           STOP RUN.
