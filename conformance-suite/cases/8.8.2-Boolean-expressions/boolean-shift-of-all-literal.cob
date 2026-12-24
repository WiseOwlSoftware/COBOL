      *>--- conformance-case
      *> id: boolean-shift-of-all-literal
      *> rules: [SR-8.8.2-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: boolean_shift_operands_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR5: "The first operand in a boolean shift
      *> operation shall not be the figurative constant ALL literal.
      *> The second operand shall be an integer operand." The first
      *> operand of the marked shift is ALL literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RC027D8E.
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
<<         COMPUTE R = ALL B"01" B-SHIFT-L 2
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-SHIFT-R 1 END-COMPUTE
           MOVE R TO X
           DISPLAY X
           STOP RUN.
