      *>--- conformance-case
      *> id: boolean-expression-ends-with-binary-operator
      *> rules: [SR-8.8.2-2, 2014-SR-8.8.2-2, 2002-SR-8.8.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: boolean_expression_first_and_last_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR2 (§2002:8.8.2 SR2, §2014:8.8.2 SR2): an
      *> expression whose preceding operator is no shift operator
      *> "shall end with one of the following:" a right parenthesis, an
      *> identifier that references a boolean data item, or a boolean
      *> literal. The marked expression ends with the operator B-OR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R3BC2BE5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 1(4) VALUE B"1100".
       01  Q PIC 1(4) VALUE B"1010".
       01  N PIC 9(4) VALUE 1010.
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = P B-AND Q
           MOVE R TO X
           DISPLAY X
<<         COMPUTE R = P B-OR END-COMPUTE
           MOVE R TO X
           DISPLAY X
           MOVE N TO X
           DISPLAY X
           STOP RUN.
