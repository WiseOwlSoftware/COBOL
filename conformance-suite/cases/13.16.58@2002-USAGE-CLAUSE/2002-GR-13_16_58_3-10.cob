      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-10
      *> rules: [2002-GR-13.16.58.3-10, 2014-GR-13.18.60.3-10]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-6, 2014-A.3-17]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR10 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PKDEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC S9(5) USAGE PACKED-DECIMAL.
       01 Q PIC S9(3)V99 USAGE PACKED-DECIMAL.
       01 E PIC +9(5).
       01 F PIC +9(3).99.
       PROCEDURE DIVISION.
           MOVE 99999 TO P
           MOVE P TO E
           DISPLAY E
           MOVE -99999 TO P
           MOVE P TO E
           DISPLAY E
           MOVE -999.99 TO Q
           MOVE Q TO F
           DISPLAY F
           STOP RUN.
