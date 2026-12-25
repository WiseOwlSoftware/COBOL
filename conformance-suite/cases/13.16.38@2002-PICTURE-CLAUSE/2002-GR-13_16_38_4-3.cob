      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-3
      *> rules: [2002-GR-13.16.38.4-3, 2014-GR-13.18.40.4-3,
      *>    2014-GR-13.18.40.3-13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR3 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIMPINS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC 99B99/99.
       01 E2 PIC 9,999.
       01 E3 PIC 9909.
       PROCEDURE DIVISION.
           MOVE 123456 TO E1
           MOVE 1234 TO E2
           MOVE 123 TO E3
           DISPLAY E1
           DISPLAY E2
           DISPLAY E3
           STOP RUN.
