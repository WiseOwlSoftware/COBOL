      *>--- conformance-case
      *> id: 2002-RV-15_12_3-2
      *> rules: [2002-RV-15.12.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.12.3 RV2 (BYTE-LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 3.
       01 GRP.
          05 ITEM PIC X(4) OCCURS 1 TO 10 TIMES DEPENDING ON WS-N.
       01 LEN PIC 9(4).
       01  LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE LEN = FUNCTION BYTE-LENGTH(GRP)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           MOVE 5 TO WS-N
           COMPUTE LEN = FUNCTION BYTE-LENGTH(GRP)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           STOP RUN.
