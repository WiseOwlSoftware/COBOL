      *>--- conformance-case
      *> id: SR-13_18_40_3-34
      *> rules: [SR-13.18.40.3-34, SR-13.18.40.6-p5, GR-14.4.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR34 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EDIT PIC $999.99+.
       PROCEDURE DIVISION.
           MOVE 12.5 TO WS-EDIT
           DISPLAY WS-EDIT
           MOVE -3.25 TO WS-EDIT
           DISPLAY WS-EDIT
           STOP RUN.
