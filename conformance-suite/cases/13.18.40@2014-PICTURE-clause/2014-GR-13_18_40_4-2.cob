      *>--- conformance-case
      *> id: 2014-GR-13_18_40_4-2
      *> rules: [2014-GR-13.18.40.4-2, GR-13.18.40.5-2,
      *>    2002-GR-13.16.38.4-2, GR-13.18.40.4-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR2, §2014:13.18.40.4 GR2 and
      *> §2023:13.18.40.5 GR2, the table of the
      *> types of editing: a floating-point edited result has simple
      *> insertion, special insertion and fixed insertion in the
      *> significand and none in the exponent.
      *> The value is 1.234 times 10 to the third power, and its most
      *> significant digit is the first digit of the significand
      *> (§2023:14.6.8.4 GR1). FB, FZ, FS and FC have the simple
      *> insertion symbols B, 0, / and the comma, each with the sign in
      *> front (fixed insertion) and the point (special insertion).
      *> A compiler that has no simple insertion there refuses the
      *> pictures or prints a digit in its place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ER2F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FB PIC +9B9.9E+99.
       01 FZ PIC -909.9E+99.
       01 FS PIC +9/9.9E+99.
       01 FC PIC +9,99.9E+99.
       PROCEDURE DIVISION.
           MOVE 1234 TO FB
           MOVE -1234 TO FZ
           MOVE 1234 TO FS
           MOVE 1234 TO FC
           DISPLAY "[" FB "]"
           DISPLAY "[" FZ "]"
           DISPLAY "[" FS "]"
           DISPLAY "[" FC "]"
           STOP RUN.
