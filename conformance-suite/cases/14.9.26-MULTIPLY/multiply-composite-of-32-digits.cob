      *>--- conformance-case
      *> id: multiply-composite-of-32-digits
      *> rules: [2002-SR-14.8.25.2-4, 2014-SR-14.9.25.2-4,
      *>    SR-14.9.26.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: multiply_composite_of_31_digits
      *> source-format: fixed
      *>---
      *> §2023:14.9.26.3 SR4 (§2014:14.9.25.2 SR4, §2002:14.8.25.2
      *> SR4): "When native arithmetic is in effect, the composite of
      *> operands described in 14.7.7, Arithmetic statements, is
      *> determined by using all of the operands in the statement."
      *> §2023:14.7.7: the composite results from the superimposition
      *> of the operands aligned on their decimal points, and "the
      *> composite of operands shall not contain more than 31
      *> digits".
      *> A has 12 decimal places and B 20 integer places, so the
      *> composite has 32 digits; neither has more than 20. No
      *> OPTIONS paragraph is written, so native arithmetic is in
      *> effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULCMP32.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(12) VALUE 0.5.
       01 B PIC 9(20) VALUE 2.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<       MULTIPLY A BY B
           MOVE B TO E
           DISPLAY "[" E "]"
           STOP RUN.
