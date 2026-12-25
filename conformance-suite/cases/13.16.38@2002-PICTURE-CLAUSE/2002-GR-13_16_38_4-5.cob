      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-5
      *> rules: [2002-GR-13.16.38.4-5, 2014-SR-13.18.40.2-23,
      *>    2014-GR-13.18.40.4-5, GR-13.18.40.5-5,
      *>    GR-13.18.40.4-14, 2002-SR-13.16.38.2-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR5 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIXINS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC +999.
       01 E2 PIC 999-.
       01 E3 PIC 999CR.
       01 E4 PIC 999DB.
       01 E5 PIC $999.
       PROCEDURE DIVISION.
           MOVE 12 TO E1
           DISPLAY "[" E1 "]"
           MOVE -12 TO E1
           DISPLAY "[" E1 "]"
           MOVE 12 TO E2
           DISPLAY "[" E2 "]"
           MOVE -12 TO E2
           DISPLAY "[" E2 "]"
           MOVE 12 TO E3
           DISPLAY "[" E3 "]"
           MOVE -12 TO E3
           DISPLAY "[" E3 "]"
           MOVE 12 TO E4
           DISPLAY "[" E4 "]"
           MOVE -12 TO E4
           DISPLAY "[" E4 "]"
           MOVE 12 TO E5
           DISPLAY "[" E5 "]"
           STOP RUN.
