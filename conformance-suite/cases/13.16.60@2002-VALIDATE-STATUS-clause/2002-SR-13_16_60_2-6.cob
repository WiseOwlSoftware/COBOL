      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-6
      *> rules: [2002-SR-13.16.60.2-6, 2014-SR-13.18.62.2-7]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.2 SR6 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 F PIC 99 OCCURS 2.
       01 STATS.
          05 S1 PIC X VALIDATE-STATUS IS "Y" WHEN NO ERROR FOR F (1).
          05 S2 PIC X VALIDATE-STATUS IS "E" WHEN ERROR FOR F (2).
          05 T PIC X OCCURS 2 VALIDATE-STATUS IS "B" WHEN ERROR FOR F.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "NNNN" TO STATS
           MOVE "12AB" TO REC
           VALIDATE REC
           DISPLAY S1
           DISPLAY S2
           DISPLAY T (2)
           STOP RUN.
