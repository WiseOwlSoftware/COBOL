      *>--- conformance-case
      *> id: boolean-operand-all-alphanumeric-literal
      *> rules: [SR-8.8.2-p1, 2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: boolean-operand-all-alphanumeric-literal-control
      *> source-format: fixed
      *>---
      *> §2014:8.8.2 p1 (§2023:8.8.2 p1, §2002:8.8.2 p1) lists what a
      *> boolean expression may be, among them "the figurative constant
      *> ALL literal, where literal is a boolean literal". The literal
      *> of ALL "1" is alphanumeric.
      *> Fails if the character 1 of the literal is taken for the
      *> boolean value 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLALA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 1(4) VALUE B"1010".
       01 R PIC 1(4) VALUE B"0000".
       01 E PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R = P B-AND ALL "1"
           MOVE R TO E
           DISPLAY E
           STOP RUN.
