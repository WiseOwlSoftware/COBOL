      *>--- conformance-case
      *> id: boolean_expression_first_and_last_control
      *> rules: [SR-8.8.2-1, 2014-SR-8.8.2-1, 2002-SR-8.8.2-1,
      *>    SR-8.8.2-2, 2014-SR-8.8.2-2, 2002-SR-8.8.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR1 (§2002:8.8.2 SR1, §2014:8.8.2 SR1): "A boolean
      *> expression shall begin with one of the following:" a left
      *> parenthesis, an identifier that references a boolean data
      *> item, a boolean literal, or the unary operator B-NOT.
      *> §2023:8.8.2 SR2 (§2002:8.8.2 SR2, §2014:8.8.2 SR2): an
      *> expression whose preceding operator is no shift operator
      *> "shall end with one of the following:" a right parenthesis, an
      *> identifier that references a boolean data item, or a boolean
      *> literal.
      *> The control of the refusals of another beginning or end: 1100
      *> B-AND 1010 is 1000 and 1100 B-OR 1010 is 1110.
      *> Fails if an expression that begins and ends with a boolean
      *> item is refused, or has another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1BOOLX.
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
           COMPUTE R = P B-OR Q END-COMPUTE
           MOVE R TO X
           DISPLAY X
           MOVE N TO X
           DISPLAY X
           STOP RUN.
