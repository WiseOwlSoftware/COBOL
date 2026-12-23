      *>--- conformance-case
      *> id: 2002-GR-8_7_2-T2_1
      *> rules: [2002-GR-8.7.2-T2.1, 2014-GR-8.7.2-T2.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.2 Table 2 row 1 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNOT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B2-X PIC X(4).
       01 B1 PIC 1(4) VALUE B"0101".
       01 B2 PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE B2 = B-NOT B1
           MOVE B2 TO B2-X
           DISPLAY B2-X
           STOP RUN.
