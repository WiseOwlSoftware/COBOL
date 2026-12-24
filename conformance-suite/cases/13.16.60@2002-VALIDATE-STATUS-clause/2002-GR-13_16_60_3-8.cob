      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-8
      *> rules: [2002-GR-13.16.60.3-8, 2014-GR-13.18.62.3-8]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR8 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 D PIC 9 OCCURS 3.
       01 STAT.
          05 S PIC X OCCURS 3
               VALIDATE-STATUS IS "E" WHEN ERROR FOR D
               VALIDATE-STATUS IS "K" WHEN NO ERROR FOR D.
       PROCEDURE DIVISION.
           MOVE "1X3" TO REC
           MOVE "---" TO STAT
           VALIDATE REC
           DISPLAY STAT
           MOVE "X2X" TO REC
           VALIDATE REC
           DISPLAY STAT
           STOP RUN.
