      *>--- conformance-case
      *> id: GR-8_5_1_6_3-p4
      *> rules: [GR-8.5.1.6.3-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 8.5.1.6.3: the implicit filler positions of a
      *> record follow its bit data items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITFIL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 B1 PIC 1(3) USAGE BIT.
          05 C1 PIC X.
          05 B2 PIC 1(3) USAGE BIT.
          05 C2 PIC X.
       01 N PIC Z.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(G) TO N
           DISPLAY N
           STOP RUN.
