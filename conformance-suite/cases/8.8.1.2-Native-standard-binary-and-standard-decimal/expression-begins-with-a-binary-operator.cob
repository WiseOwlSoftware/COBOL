      *>--- conformance-case
      *> id: expression-begins-with-a-binary-operator
      *> rules: [GR-8.8.1.2-5]
      *> flag: {kind: syntax, at: {from: 2023}, why: "the form of
      *>    an expression is read in the text"}
      *> control: expression_begins_with_an_operand_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.2 (5): an arithmetic expression may begin only
      *> with a left parenthesis, a plus or minus sign, an identifier
      *> or a literal. This one begins with an asterisk.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPBEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  R PIC S9(4).
       01  E PIC -ZZ9.
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE R = * A * B.
           MOVE R TO E
           DISPLAY "R=" E
           STOP RUN.
