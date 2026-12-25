      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-17
      *> rules: [2002-GR-13.16.38.3-17, 2014-DOC-A.4.8-8,
      *>    2014-GR-13.18.40.4-15, 2002-GR-13.16.38.4-15]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR17 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9 LOCALE SIZE 3.
       PROCEDURE DIVISION.
           MOVE 5 TO E
           DISPLAY "[" E "]"
           MOVE 0 TO E
           DISPLAY "[" E "]"
           STOP RUN.
