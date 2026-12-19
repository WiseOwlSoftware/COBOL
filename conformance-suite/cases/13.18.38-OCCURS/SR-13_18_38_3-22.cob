      *>--- conformance-case
      *> id: SR-13_18_38_3-22
      *> rules: [SR-13.18.38.3-22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR22 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOLAST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 CNT PIC 9.
          05 TBL OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
             10 T-A PIC X.
             10 T-B PIC X.
       01 LEN PIC 99.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 3 TO CNT
           MOVE "A" TO T-A (1)
           MOVE "B" TO T-B (1)
           MOVE "C" TO T-A (2)
           MOVE "D" TO T-B (2)
           MOVE "E" TO T-A (3)
           MOVE "F" TO T-B (3)
           DISPLAY REC
           MOVE FUNCTION LENGTH (REC) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           DISPLAY TBL (2)
           STOP RUN.
