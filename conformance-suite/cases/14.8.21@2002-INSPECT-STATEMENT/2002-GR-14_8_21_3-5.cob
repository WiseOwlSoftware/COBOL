      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-5
      *> rules: [2002-GR-14.8.21.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR5 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 1.
       01 TBL VALUE "ABCD".
          05 X PIC X OCCURS 4 TIMES.
       01 WS-STR PIC X(6) VALUE "AAABBB".
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           INSPECT WS-STR TALLYING CNT FOR ALL X(CNT)
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           STOP RUN.
