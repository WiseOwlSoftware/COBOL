      *>--- conformance-case
      *> id: boolean-shift-by-a-boolean-item
      *> rules: [SR-8.8.2-2, SR-8.8.2-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: boolean_shift_operands_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR2: "A boolean expression where the preceding
      *> operator is a boolean shift operator shall end with one of the
      *> following:" a right parenthesis or an integer operand. An
      *> identifier of a boolean data item ends every other boolean
      *> expression only.
      *> §2023:8.8.2 SR5: "The second operand shall be an integer
      *> operand."
      *> The marked shift ends with a boolean item. Fails if one list
      *> of last operands is used after every operator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSHBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 1(4) VALUE B"1100".
       01  Q PIC 1(4) VALUE B"0001".
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = P B-SHIFT-L 1
           MOVE R TO X
           DISPLAY X
<<         COMPUTE R = P B-SHIFT-R Q
           MOVE R TO X
           DISPLAY X
           STOP RUN.
