      *>--- conformance-case
      *> id: 2014-AR-15_16_2-1-2-control
      *> rules: [2014-AR-15.16.2-1, AR-15.17.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-AR-15_16_2-1-2: argument-1 is the integer
      *> item I. The value is 100 + 1 / 100000 (§2023:15.17.4 RV1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(7)V9 VALUE 100.5.
       01 I PIC 9(7) VALUE 100.
       01 R PIC Z(6)9.9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R =
<<             FUNCTION COMBINED-DATETIME(I, 1)
           DISPLAY R
           STOP RUN.
