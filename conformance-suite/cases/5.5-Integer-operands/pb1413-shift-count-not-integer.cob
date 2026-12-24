      *>--- conformance-case
      *> id: pb1413-shift-count-not-integer
      *> rules: [SR-5.5-2, SR-8.8.2-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: boolean_shift_operands_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR5: "The first operand in a boolean shift
      *> operation shall not be the figurative constant ALL literal.
      *> The second operand shall be an integer operand." §2023:5.5
      *> SR2a: "if that operand is a literal, it shall be an integer
      *> literal". The second operand of the marked shift is 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R0FDA752.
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
<<         COMPUTE R = P B-SHIFT-R 1.5
           MOVE R TO X
           DISPLAY X
           COMPUTE R = B"0110" B-SHIFT-L 2
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-SHIFT-R 1 END-COMPUTE
           MOVE R TO X
           DISPLAY X
           STOP RUN.
