      *>--- conformance-case
      *> id: boolean-operand-figurative-space
      *> rules: [SR-8.8.2-p1, 2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: boolean-operand-literals-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 (§2014:8.8.2, §2002:8.8.2): a boolean expression
      *> may be "the figurative constant ZERO (ZEROS, ZEROES)" or an
      *> ALL literal, and no other figurative constant. The operand is
      *> SPACE. Fails if the compiler takes every figurative constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10BOL3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 1(4) VALUE B"1100".
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = P B-OR B"1010"
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-XOR ALL B"1"
           MOVE R TO X
           DISPLAY X
<<       COMPUTE R = P B-OR SPACE
           MOVE R TO X
           DISPLAY X
           STOP RUN.
