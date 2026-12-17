      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-4
      *> rules: [2002-GR-13.16.38.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR4 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XX(2).
       01 B PIC X(2)BX.
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO A
           DISPLAY "[" A "]"
           MOVE "XYZW" TO B
           DISPLAY "[" B "]"
           STOP RUN.
