      *>--- conformance-case
      *> id: boolean_shift_operands_control
      *> rules: [SR-8.8.2-2, SR-8.8.2-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR2: "A boolean expression where the preceding
      *> operator is a boolean shift operator shall end with one of the
      *> following:" a right parenthesis or an integer operand.
      *> §2023:8.8.2 SR5: "The first operand in a boolean shift
      *> operation shall not be the figurative constant ALL literal.
      *> The second operand shall be an integer operand."
      *> The control of the refusals of other operands: 1100 shifted
      *> left by 1 is 1000, shifted right by 2 is 0011; 0110 shifted
      *> left by 2 is 1000; 1100 shifted right by 1 is 0110.
      *> Fails if a shift of a boolean operand by an integer operand is
      *> refused, or has another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1BSHFT.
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
           COMPUTE R = P B-SHIFT-R 1 END-COMPUTE
           MOVE R TO X
           DISPLAY X
           STOP RUN.
