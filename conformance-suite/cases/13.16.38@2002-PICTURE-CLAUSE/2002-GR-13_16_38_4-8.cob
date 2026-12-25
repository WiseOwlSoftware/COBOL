      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-8
      *> rules: [2002-GR-13.16.38.4-8, 2014-GR-13.18.40.4-8,
      *>    2014-GR-13.18.40.4-2, 2002-GR-13.16.38.4-2,
      *>    2002-GR-14.5.8-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR8 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPEZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC S9V999 VALUE 0.
       01 WS-FE  PIC +9.999E+99.
       PROCEDURE DIVISION.
           MOVE WS-SRC TO WS-FE
           DISPLAY WS-FE
           STOP RUN.
