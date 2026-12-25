      *>--- conformance-case
      *> id: 2002-GR-13_16_42_3-1
      *> rules: [2002-GR-13.16.42.3-1, 2014-GR-13.18.44.3-1,
      *>    GR-13.18.44.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.42.3 GR1 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC X(3).
       01  B        REDEFINES A PIC X(6).
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO B
           DISPLAY A
           DISPLAY B
           MOVE "XYZ" TO A
           DISPLAY A
           DISPLAY B
           STOP RUN.
