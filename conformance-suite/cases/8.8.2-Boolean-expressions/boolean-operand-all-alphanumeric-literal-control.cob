      *>--- conformance-case
      *> id: boolean-operand-all-alphanumeric-literal-control
      *> rules: [SR-8.8.2-p1, 2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of boolean-operand-all-alphanumeric-literal: the
      *> literal is a boolean literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLALAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 1(4) VALUE B"1010".
       01 R PIC 1(4) VALUE B"0000".
       01 E PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = P B-AND ALL B"1"
           MOVE R TO E
           DISPLAY E
           STOP RUN.
