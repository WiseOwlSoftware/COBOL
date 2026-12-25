      *>--- conformance-case
      *> id: GR-13_18_19_4-2
      *> rules: [GR-13.18.19.4-2, 2014-GR-13.18.19.3-2, FMT-13.18.19.2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.19.4 GR2 (DYNAMIC LENGTH clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.19.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DYN-ITEM PIC X DYNAMIC LENGTH LIMIT 5.
       01 LEN-OUT PIC 9.
       01  LEN-OUT-E PIC X.
       PROCEDURE DIVISION.
           MOVE "ABC" TO DYN-ITEM
           DISPLAY DYN-ITEM
           MOVE FUNCTION LENGTH(DYN-ITEM) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           MOVE "ABCDEFGH" TO DYN-ITEM
           DISPLAY DYN-ITEM
           MOVE FUNCTION LENGTH(DYN-ITEM) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           STOP RUN.
