      *>--- conformance-case
      *> id: 2002-RV-15_12_3-2-2
      *> rules: [2002-RV-15.12.3-2, 2014-RV-15.13.3-2, RV-15.14.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.12.3 RV2 (BYTE-LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLRECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 C1 PIC 99 VALUE 3.
          05 I1 PIC X(4) OCCURS 1 TO 10 TIMES DEPENDING ON C1.
       01 TY TYPEDEF.
          05 C2 PIC 99.
          05 I2 PIC X(4) OCCURS 1 TO 10 TIMES DEPENDING ON C2.
       01 BL BASED.
          05 C3 PIC 99.
          05 I3 PIC X(4) OCCURS 1 TO 10 TIMES DEPENDING ON C3.
       01 LEN PIC 9(4).
       01 LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE LEN = FUNCTION BYTE-LENGTH(G1)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           COMPUTE LEN = FUNCTION BYTE-LENGTH(TY)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           COMPUTE LEN = FUNCTION BYTE-LENGTH(BL)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           SET ADDRESS OF BL TO ADDRESS OF G1
           COMPUTE LEN = FUNCTION BYTE-LENGTH(BL)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           STOP RUN.
