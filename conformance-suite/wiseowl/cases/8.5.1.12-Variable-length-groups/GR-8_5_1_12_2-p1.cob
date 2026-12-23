      *>--- conformance-case
      *> id: GR-8_5_1_12_2-p1
      *> rules: [GR-8.5.1.12.2-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.2. Neighbouring dynamic-length items correspond one to one, left
      *> to right (D-DYNAMIC-LENGTH-PAIRING).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGADJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 F1 PIC X(3) VALUE "abc".
          05 D1 PIC X DYNAMIC LENGTH.
          05 D2 PIC X DYNAMIC LENGTH.
          05 Y1 PIC X VALUE "y".
       01 G2.
          05 F2 PIC X(3).
          05 E1 PIC X DYNAMIC LENGTH.
          05 E2 PIC X DYNAMIC LENGTH.
          05 Y2 PIC X.
       PROCEDURE DIVISION.
           MOVE "11" TO D1
           MOVE "222" TO D2
           MOVE G1 TO G2
           DISPLAY "[" E1 "][" E2 "]" Y2
           STOP RUN.
