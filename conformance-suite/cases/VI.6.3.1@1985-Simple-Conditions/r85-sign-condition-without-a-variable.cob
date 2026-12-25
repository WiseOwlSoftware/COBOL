      *>--- conformance-case
      *> id: r85-sign-condition-without-a-variable
      *> rules: [1985-GR-VI.6.3.1.5-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-sign-condition-without-a-variable-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.5: "Arithmetic-expression-1 must contain at
      *> least one reference to a variable."
      *> The expression is a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85SLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
<<         IF 5 IS POSITIVE DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
