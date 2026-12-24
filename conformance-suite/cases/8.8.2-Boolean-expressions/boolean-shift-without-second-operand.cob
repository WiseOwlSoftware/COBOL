      *>--- conformance-case
      *> id: boolean-shift-without-second-operand
      *> rules: [SR-8.8.2-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: boolean_shift_operands_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR2: "A boolean expression where the preceding
      *> operator is a boolean shift operator shall end with one of the
      *> following:" a right parenthesis or an integer operand. The
      *> marked expression ends with the shift operator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R8B3C4FF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 1(4) VALUE B"1100".
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = P B-SHIFT-L 1
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-SHIFT-R 2
           MOVE R TO X
           DISPLAY X
           COMPUTE R = B"0110" B-SHIFT-L 2
           MOVE R TO X
           DISPLAY X
<<         COMPUTE R = P B-SHIFT-R END-COMPUTE
           MOVE R TO X
           DISPLAY X
           STOP RUN.
