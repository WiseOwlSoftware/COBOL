      *>--- conformance-case
      *> id: GR-8_5_1_12_1-p4
      *> rules: [GR-8.5.1.12.1-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.12.1. The arm of two fixed-length groups. An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 P PIC X(3) VALUE "abc".
       01 G2.
          05 Q PIC X(2).
          05 R PIC X(2).
       PROCEDURE DIVISION.
           MOVE G1 TO G2
           DISPLAY "[" G2 "]"
           IF G1 = G2 DISPLAY "EQ" ELSE DISPLAY "NE".
           STOP RUN.
