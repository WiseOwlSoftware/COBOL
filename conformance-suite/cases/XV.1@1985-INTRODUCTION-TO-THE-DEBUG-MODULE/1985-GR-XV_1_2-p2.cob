      *>--- conformance-case
      *> id: 1985-GR-XV_1_2-p2
      *> rules: [1985-GR-XV.1.2-p2, 1985-GR-XV.1.3.4-p1]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The expected lines hold only
      *> where the object time switch is on, and that switch "cannot be
      *> addressed in the program; it is controlled outside the COBOL
      *> environment" (§1985:XV.1.3.4). the test DISPLAYs a numeric
      *> item as it is, and "Any conversion of data required between
      *> literal-1 or the data item referenced by identifier-1 and the
      *> hardware device is defined by the implementor"
      *> (§1985:VI.6.10.4 GR1), so the form of the digits is the
      *> implementor's. No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:XV.1.2 p2; §1985:XV.1.3.4 p1 (INTRODUCTION TO THE DEBUG
      *> MODULE). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-19.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-19 p02: the object time switch (1985 XV.1.3.4 p1). Run
      * with WISEOWL_COBOL_DEBUG=OFF: no DBG line; ON: DBG lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P02DBG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE FOR DEBUGGING ON P1 ALL REFERENCES OF W.
       D-PARA.
           DISPLAY "DBG " DEBUG-NAME.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           PERFORM P1.
           MOVE 5 TO W.
           DISPLAY "W " W.
           STOP RUN.
       P1.
           DISPLAY "P1".
