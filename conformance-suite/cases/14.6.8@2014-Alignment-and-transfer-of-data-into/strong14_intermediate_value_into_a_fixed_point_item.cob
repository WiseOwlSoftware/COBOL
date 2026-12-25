      *>--- conformance-case
      *> id: strong14_intermediate_value_into_a_fixed_point_item
      *> rules: [2014-GR-14.6.8.1-1, GR-14.6.8.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:14.6.8.1 GR1 (§2023:14.6.8.2 GR1): the value of an
      *> intermediate data item "is treated as if it had been converted
      *> to a fixed-point value". Under standard-decimal arithmetic
      *> every operand and result here is an exact value of the
      *> standard-decimal intermediate data item (34 digits), so the
      *> text gives each digit that is stored: 4.35 * 100 = 435; 1 / 8
      *> = 0.125, of which V99 keeps .12; 1234567890123456789 * 3 + 0.5
      *> = 3703703670370370367.5. A compiler whose intermediate value
      *> is a binary floating-point one stores 434 in the first item,
      *> and loses digits in the third.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14IVF.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V99 VALUE 4.35.
       01 H PIC 9(3) VALUE 100.
       01 EIGHT PIC 9 VALUE 8.
       01 L PIC 9(19) VALUE 1234567890123456789.
       01 R1 PIC 9(3).
       01 R1-X REDEFINES R1 PIC X(3).
       01 R2 PIC 9V99.
       01 R2-X REDEFINES R2 PIC X(3).
       01 R3 PIC 9(19)V9.
       01 R3-X REDEFINES R3 PIC X(20).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R1 = A * H
           DISPLAY R1-X
           COMPUTE R2 = 1 / EIGHT
           DISPLAY R2-X
           COMPUTE R3 = L * 3 + 0.5
           DISPLAY R3-X
           STOP RUN.
