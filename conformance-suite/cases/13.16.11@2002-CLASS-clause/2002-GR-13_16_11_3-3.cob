      *>--- conformance-case
      *> id: 2002-GR-13_16_11_3-3
      *> rules: [2002-GR-13.16.11.3-3, 2014-GR-13.18.11.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.11.3 GR3 (CLASS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 FLD PIC X(3) CLASS IS ALPHABETIC.
       01 STATS.
          05 ST-E PIC X VALIDATE-STATUS IS "E"
                WHEN ERROR ON CONTENT FOR FLD.
          05 ST-N PIC X VALIDATE-STATUS IS "N"
                WHEN NO ERROR ON CONTENT FOR FLD.
       PROCEDURE DIVISION.
           MOVE "A1C" TO FLD
           VALIDATE REC
           DISPLAY "BAD:" ST-E
           MOVE "ABC" TO FLD
           VALIDATE REC
           DISPLAY "GOOD:" ST-N
           STOP RUN.
