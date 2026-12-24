      *>--- conformance-case
      *> id: pb1413-shift-count-compound
      *> rules: [SR-8.8.2-2, SR-8.8.2-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: boolean_shift_operands_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR2: "A boolean expression where the preceding
      *> operator is a boolean shift operator shall end with one of the
      *> following:" a right parenthesis or an integer operand.
      *> §2023:8.8.2 SR5: "The first operand in a boolean shift
      *> operation shall not be the figurative constant ALL literal.
      *> The second operand shall be an integer operand." §2023:5.5
      *> lists the operands that are integer operands: a literal, a
      *> data item and an integer function, no arithmetic expression.
      *> The marked expression goes on after its integer operand with
      *> an operator that is no boolean one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7E85E65.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 1(4) VALUE B"1100".
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R = P B-SHIFT-L 1 + 1
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-SHIFT-R 2
           MOVE R TO X
           DISPLAY X
           COMPUTE R = B"0110" B-SHIFT-L 2
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-SHIFT-R 1 END-COMPUTE
           MOVE R TO X
           DISPLAY X
           STOP RUN.
