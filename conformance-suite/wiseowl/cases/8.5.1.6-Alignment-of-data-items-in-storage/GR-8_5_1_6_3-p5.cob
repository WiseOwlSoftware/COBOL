      *>--- conformance-case
      *> id: GR-8_5_1_6_3-p5
      *> rules: [GR-8.5.1.6.3-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.3. Alignment of bit items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 X PIC 1 USAGE BIT VALUE B"0".
          05 G.
             10 B1 PIC 1(3) USAGE BIT VALUE B"101".
             10 B1X PIC 1(4) USAGE BIT VALUE B"0000".
          05 G2 REDEFINES G PIC 1(7) USAGE BIT.
       PROCEDURE DIVISION.
           IF G2 = B"1010000"
               DISPLAY "ALIGNED"
           ELSE
               DISPLAY "MISALIGNED"
           END-IF
           STOP RUN.
