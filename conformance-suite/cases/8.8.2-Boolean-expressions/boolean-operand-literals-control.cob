      *>--- conformance-case
      *> id: boolean-operand-literals-control
      *> rules: [SR-8.8.2-p1, 2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of three refusals, each this program with one
      *> operand changed: boolean-operand-alphanumeric-literal,
      *> boolean-operand-all-alphanumeric-literal and
      *> boolean-operand-figurative-space. §2023:8.8.2: a boolean
      *> expression may be "a boolean literal", "the figurative
      *> constant ZERO (ZEROS, ZEROES)" or "the figurative constant ALL
      *> literal, where literal is a boolean literal". 1100 or 1010 is
      *> 1110, 1100 exclusive or 1111 is 0011, and 1100 or 0000 is
      *> 1100.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10BOLC.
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
           COMPUTE R = P B-OR ZERO
           MOVE R TO X
           DISPLAY X
           STOP RUN.
