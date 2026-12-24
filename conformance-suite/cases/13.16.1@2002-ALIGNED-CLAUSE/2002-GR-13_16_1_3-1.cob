      *>--- conformance-case
      *> id: 2002-GR-13_16_1_3-1
      *> rules: [GR-13.18.1.4-1, 2002-GR-13.16.1.3-1,
      *>    2014-GR-13.18.1.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.1.3 GR1 (ALIGNED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.1.4 GR1. Fails if ALIGNED does not move B2 to a
      *> byte of its own: G2 would have the size of G1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A1 PIC 1(3) USAGE BIT.
          05 B1 PIC 1(4) USAGE BIT.
       01 G2.
          05 A2 PIC 1(3) USAGE BIT.
          05 B2 PIC 1(4) USAGE BIT ALIGNED.
       01 N1 PIC 9.
       01 N2 PIC 9.
       01  N1-E PIC X.
       01  N2-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(G1) TO N1
           MOVE FUNCTION BYTE-LENGTH(G2) TO N2
           MOVE N1 TO N1-E
           DISPLAY N1-E
           MOVE N2 TO N2-E
           DISPLAY N2-E
           STOP RUN.
