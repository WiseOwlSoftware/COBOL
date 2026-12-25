      *>--- conformance-case
      *> id: GR-8_5_1_6_3-p1
      *> rules: [GR-8.5.1.6.3-p1, 2014-GR-8.5.1.5.3-p1,
      *>    2002-GR-8.5.1.5.3-p1, GR-8.5.1.6.3-p5,
      *>    2014-GR-8.5.1.5.3-p5, 2002-GR-8.5.1.5.3-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.3. Alignment of bit items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITRUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1.
          05 G1 GROUP-USAGE BIT.
             10 A1 PIC 1(3) USAGE BIT.
          05 G2 GROUP-USAGE BIT.
             10 A2 PIC 1(5) USAGE BIT.
       01 W2.
          05 B3 PIC 1(3) USAGE BIT.
          05 G3 GROUP-USAGE BIT.
             10 A3 PIC 1(5) USAGE BIT.
       01 W3.
          05 G4 GROUP-USAGE BIT.
             10 A4 PIC 1(3) USAGE BIT.
          05 B5 PIC 1(5) USAGE BIT.
       01 N PIC Z.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(W1) TO N
           DISPLAY N
           MOVE FUNCTION BYTE-LENGTH(W2) TO N
           DISPLAY N
           MOVE FUNCTION BYTE-LENGTH(W3) TO N
           DISPLAY N
           STOP RUN.
