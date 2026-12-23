      *>--- conformance-case
      *> id: 2002-GR-8_7_2-T1_3
      *> rules: [2002-GR-8.7.2-T1.3, 2014-GR-8.7.2-T1.3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.2 Table 1 row 3 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BXOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WR-X PIC X(4).
       01 WA PIC 1(4) VALUE B"1100".
       01 WB PIC 1(4) VALUE B"1010".
       01 WR PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE WR = WA B-XOR WB
           MOVE WR TO WR-X
           DISPLAY WR-X
           STOP RUN.
