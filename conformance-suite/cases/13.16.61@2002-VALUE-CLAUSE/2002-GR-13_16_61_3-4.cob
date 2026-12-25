      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-4
      *> rules: [2002-GR-13.16.61.3-4, 2014-GR-13.18.63.3-4,
      *>    GR-13.18.63.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR4 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       01 N PIC 99 VALUE 42.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE N TO N-E
           DISPLAY A " " N-E.
           MOVE "XYZ" TO A.
           MOVE 7 TO N.
           MOVE N TO N-E
           DISPLAY A " " N-E.
           INITIALIZE A N ALL TO VALUE.
           MOVE N TO N-E
           DISPLAY A " " N-E.
           STOP RUN.
