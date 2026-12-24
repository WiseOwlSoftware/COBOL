      *>--- conformance-case
      *> id: boolean-expression-begins-with-numeric-item
      *> rules: [SR-8.8.2-1, 2014-SR-8.8.2-1, 2002-SR-8.8.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: boolean_expression_first_and_last_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR1 (§2002:8.8.2 SR1, §2014:8.8.2 SR1): "A boolean
      *> expression shall begin with one of the following:" a left
      *> parenthesis, an identifier that references a boolean data
      *> item, a boolean literal, or the unary operator B-NOT. The
      *> marked expression begins with an identifier of a numeric data
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RC0C7E8F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 1(4) VALUE B"1100".
       01  Q PIC 1(4) VALUE B"1010".
       01  N PIC 9(4) VALUE 1010.
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R = N B-AND Q
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-OR Q END-COMPUTE
           MOVE R TO X
           DISPLAY X
           MOVE N TO X
           DISPLAY X
           STOP RUN.
