      *>--- conformance-case
      *> id: GR-14_9_22_4-2
      *> rules: [GR-14.9.22.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.22.4 GR2 (INSPECT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          05 E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 CNT PIC 99 VALUE 7.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT G TALLYING CNT FOR ALL "A"
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           INSPECT G TALLYING CNT FOR CHARACTERS
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           MOVE 3 TO N
           MOVE "AAA" TO G
           INSPECT G TALLYING CNT FOR ALL "A"
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           STOP RUN.
