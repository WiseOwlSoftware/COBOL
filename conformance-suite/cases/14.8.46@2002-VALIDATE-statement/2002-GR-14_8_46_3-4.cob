      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-4
      *> rules: [2002-GR-14.8.46.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.3 GR4 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A  PIC 999.
          05 B  PIC 999.
       01 STATS.
          05 SA PIC X VALIDATE-STATUS IS "N" WHEN NO ERROR FOR A.
          05 SB PIC X VALIDATE-STATUS IS "E" WHEN ERROR FOR B.
       PROCEDURE DIVISION.
           MOVE SPACES TO STATS
           MOVE "12312A" TO REC
           VALIDATE REC
           DISPLAY SA SB
           STOP RUN.
