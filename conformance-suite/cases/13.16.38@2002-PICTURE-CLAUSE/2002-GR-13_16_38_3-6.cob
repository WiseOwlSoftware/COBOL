      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-6
      *> rules: [2002-GR-13.16.38.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR6 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICALNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A9 PIC A9.
       01 W-X9 PIC X9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO W-A9
           MOVE "7" TO W-X9
           DISPLAY "[" W-A9 "]"
           DISPLAY "[" W-X9 "]"
           STOP RUN.
