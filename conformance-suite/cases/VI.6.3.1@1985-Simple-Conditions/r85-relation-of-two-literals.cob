      *>--- conformance-case
      *> id: r85-relation-of-two-literals
      *> rules: [1985-SR-VI.6.3.1.1-p3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-relation-of-two-literals-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "The relation condition must contain at
      *> least one reference to a variable."
      *> Both operands are literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
<<         IF 1 = 1 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
