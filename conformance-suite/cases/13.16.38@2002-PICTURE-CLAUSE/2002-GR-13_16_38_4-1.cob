      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-1
      *> rules: [2002-GR-13.16.38.4-1, 2014-GR-13.18.40.4-1,
      *>    2014-GR-13.18.40.4-2, GR-13.18.40.5-1, 2002-GR-13.16.38.4-2,
      *>    GR-13.18.40.5-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR1 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDITX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E-SIMPLE  PIC 99/99.
       01 E-SPECIAL PIC 9.99.
       01 E-FIXED   PIC +999.
       01 E-FLOAT   PIC $$$9.
       01 E-ZSPACE  PIC ZZ9.
       01 E-ZSTAR   PIC **9.
       PROCEDURE DIVISION.
           MOVE 1234 TO E-SIMPLE
           MOVE 1.5 TO E-SPECIAL
           MOVE 5 TO E-FIXED
           MOVE 5 TO E-FLOAT
           MOVE 5 TO E-ZSPACE
           MOVE 5 TO E-ZSTAR
           DISPLAY "[" E-SIMPLE "]"
           DISPLAY "[" E-SPECIAL "]"
           DISPLAY "[" E-FIXED "]"
           DISPLAY "[" E-FLOAT "]"
           DISPLAY "[" E-ZSPACE "]"
           DISPLAY "[" E-ZSTAR "]"
           STOP RUN.
