      *>--- conformance-case
      *> id: GR-14_9_40_4-22
      *> rules: [GR-14.9.40.4-22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR22 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSORTKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM OCCURS 3 TIMES ASCENDING KEY IS K.
             10 K PIC 9.
       01  K-E1 PIC X.
       01  K-E2 PIC X.
       01  K-E3 PIC X.
       PROCEDURE DIVISION.
           MOVE 2 TO K(1)
           MOVE 1 TO K(2)
           MOVE 3 TO K(3)
           SORT ELEM DESCENDING KEY K
           MOVE K (1) TO K-E1
           MOVE K (2) TO K-E2
           MOVE K (3) TO K-E3
           DISPLAY K-E1 K-E2 K-E3
           STOP RUN.
