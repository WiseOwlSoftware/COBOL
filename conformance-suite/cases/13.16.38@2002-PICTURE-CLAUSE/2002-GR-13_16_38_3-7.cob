      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-7
      *> rules: [2002-GR-13.16.38.3-7, 2014-GR-13.18.40.4-3,
      *>    2014-GR-13.18.40.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR7 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EDIT PIC XXBAA/X0.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO WS-EDIT
           DISPLAY WS-EDIT
           STOP RUN.
