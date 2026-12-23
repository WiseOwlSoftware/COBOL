      *>--- conformance-case
      *> id: GR-8_5_1_6_1-p1
      *> rules: [GR-8.5.1.6.1-p1, 2014-GR-8.5.1.5.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.1. Bit items share bytes; a display item after them starts the
      *> next byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1 PIC X VALUE "X".
          05 G2 PIC 9(3) VALUE 123.
          05 G3 PIC XX VALUE "YZ".
       01 H REDEFINES G.
          05 H1 PIC XX.
          05 H2 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY H1.
           DISPLAY H2.
           DISPLAY G.
           STOP RUN.
