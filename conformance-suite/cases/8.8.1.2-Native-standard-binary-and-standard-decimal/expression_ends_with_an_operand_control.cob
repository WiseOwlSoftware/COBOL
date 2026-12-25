      *>--- conformance-case
      *> id: expression_ends_with_an_operand_control
      *> rules: [GR-8.8.1.2-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Control of expression-ends-with-a-binary-operator: the
      *> expression ends with an identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPENDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  R PIC S9(4).
       01  E PIC -ZZ9.
       PROCEDURE DIVISION.
       P1.
            COMPUTE R = A + B.
           MOVE R TO E
           DISPLAY "R=" E
           STOP RUN.
