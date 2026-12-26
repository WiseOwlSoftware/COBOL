      *>--- conformance-case
      *> id: boolean-operand-all-alphanumeric-literal
      *> rules: [SR-8.8.2-p1, 2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: boolean-operand-literals-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 (§2014:8.8.2, §2002:8.8.2): a boolean expression
      *> may be "the figurative constant ALL literal, where literal is
      *> a boolean literal". The literal of ALL "1" is an alphanumeric
      *> one. Fails if the compiler takes every ALL literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10BOL2.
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
<<       COMPUTE R = P B-XOR ALL "1"
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-OR ZERO
           MOVE R TO X
           DISPLAY X
           STOP RUN.
