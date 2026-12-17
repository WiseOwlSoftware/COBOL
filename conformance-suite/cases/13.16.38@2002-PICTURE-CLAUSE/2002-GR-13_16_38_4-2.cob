      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-2
      *> rules: [2002-GR-13.16.38.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.4 GR2 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-AE1 PIC XX/XX.
       01  WS-AE2 PIC XX0XX.
       01  WS-NE  PIC ZZ9.99.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO WS-AE1
           MOVE "ABCD" TO WS-AE2
           MOVE 5.25 TO WS-NE
           DISPLAY WS-AE1
           DISPLAY WS-AE2
           DISPLAY WS-NE
           STOP RUN.
