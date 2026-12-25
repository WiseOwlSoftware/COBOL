      *>--- conformance-case
      *> id: boolean-shift-by-an-item-with-decimals
      *> rules: [SR-8.8.2-5, SR-5.5-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: boolean_shift_operands_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR5: "The second operand shall be an integer
      *> operand." §2023:5.5 SR2b: an identifier shall reference "a
      *> fixed-point numeric data item, other than an intrinsic
      *> function, whose description does not include any digit
      *> positions to the right of the radix point."
      *> N has the integral value 1 and one digit position to the
      *> right of the radix point: its description breaks the rule.
      *> Fails if only a literal, or the value, is asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSHDEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 1(4) VALUE B"1100".
       01  N PIC 9V9 VALUE 1.
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = P B-SHIFT-L 1
           MOVE R TO X
           DISPLAY X
<<         COMPUTE R = P B-SHIFT-R N
           MOVE R TO X
           DISPLAY X
           STOP RUN.
