      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-6
      *> rules: [2002-GR-13.16.38.4-6, 2014-GR-13.18.40.4-6,
      *>    2014-SR-13.18.40.5-p6, 2002-GR-13.16.38.3-12]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> E5, E6: a simple insertion symbol "to the immediate right of
      *> this string" is part of the string, so the floating character
      *> stands in its place, directly before the first 9.
      *> §2002:13.16.38.4 GR6 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC ++++9.
       01 E2 PIC $$$9.99.
       01 E3 PIC +++.++.
       01 E4 PIC ---9.
       01 E5 PIC $$$,999.
       01 E6 PIC --/99.
       PROCEDURE DIVISION.
           MOVE -12 TO E1
           MOVE 5.5 TO E2
           MOVE 0 TO E3
           MOVE 12 TO E4
           DISPLAY "[" E1 "]"
           DISPLAY "[" E2 "]"
           DISPLAY "[" E3 "]"
           DISPLAY "[" E4 "]"
           MOVE 5 TO E5
           MOVE -5 TO E6
           DISPLAY "[" E5 "]"
           DISPLAY "[" E6 "]"
           STOP RUN.
