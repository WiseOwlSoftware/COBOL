      *>--- conformance-case
      *> id: GR-8_5_1_6_3-p2
      *> rules: [GR-8.5.1.6.3-p2, GR-8.5.1.6.3-p1,
      *>    2014-GR-8.5.1.5.3-p1, 2002-GR-8.5.1.5.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.3. A bit item after an item at a different level.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1.
               10  A  PIC 1 USAGE BIT.
           05  C  PIC 1 USAGE BIT.
       01  N  PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(G) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
