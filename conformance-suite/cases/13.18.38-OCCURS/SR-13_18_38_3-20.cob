      *>--- conformance-case
      *> id: SR-13_18_38_3-20
      *> rules: [SR-13.18.38.3-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR20 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 CNT PIC 9.
          05 TBL-GRP.
             10 ITEM PIC X OCCURS 1 TO 5 TIMES
                DEPENDING ON CNT.
       01 LEN PIC 99.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 5 TO CNT
           MOVE "ABCDE" TO TBL-GRP
           MOVE 3 TO CNT
           DISPLAY REC
           DISPLAY TBL-GRP
           MOVE FUNCTION LENGTH(REC) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           DISPLAY ITEM(2)
           STOP RUN.
