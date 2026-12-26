      *>--- conformance-case
      *> id: 2002-RV-15_12_3-2
      *> rules: [2002-RV-15.12.3-2, 2014-RV-15.13.3-2, RV-15.14.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.12.3 RV2 (BYTE-LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The rule speaks of "any data description entry subordinate to"
      *> the entry of argument-1: in GRP the table is directly under it,
      *> in G2 it is in the group GI, after the item H of 2 characters.
      *> With 3 occurrences of 4 the lengths are 12 and 14, with 5 they
      *> are 20 and 22. A compiler that looks for the DEPENDING phrase
      *> only in the entries directly under argument-1 gives 42 for G2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 3.
       01 GRP.
          05 ITEM PIC X(4) OCCURS 1 TO 10 TIMES DEPENDING ON WS-N.
       01 G2.
          05 H PIC X(2).
          05 GI.
             10 GT PIC X(4) OCCURS 1 TO 10 TIMES
                DEPENDING ON WS-N.
       01 LEN PIC 9(4).
       01  LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE LEN = FUNCTION BYTE-LENGTH(GRP)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           COMPUTE LEN = FUNCTION BYTE-LENGTH(G2)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           MOVE 5 TO WS-N
           COMPUTE LEN = FUNCTION BYTE-LENGTH(GRP)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           COMPUTE LEN = FUNCTION BYTE-LENGTH(G2)
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           STOP RUN.
