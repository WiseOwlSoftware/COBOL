      *>--- conformance-case
      *> id: SR-13_18_64_3-1
      *> rules: [SR-13.18.64.3-1, 2014-FMT-13.16.1,
      *>    2014-SR-13.18.64.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR1 (VARYING clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAB-GRP.
          05 TAB-ENT PIC 9 OCCURS 3 TIMES VARYING V-CNT FROM 1 BY 1.
       01 IX PIC 9.
       01  TAB-ENT-E1 PIC X.
       PROCEDURE DIVISION.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 3
               MOVE IX TO TAB-ENT (IX)
           END-PERFORM
           DISPLAY TAB-GRP
           MOVE TAB-ENT (2) TO TAB-ENT-E1
           DISPLAY TAB-ENT-E1
           STOP RUN.
