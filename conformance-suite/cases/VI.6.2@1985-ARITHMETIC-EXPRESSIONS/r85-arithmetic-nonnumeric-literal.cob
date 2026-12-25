      *>--- conformance-case
      *> id: r85-arithmetic-nonnumeric-literal
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-arithmetic-nonnumeric-literal-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.1: "Those identifiers and literals appearing in an
      *> arithmetic expression must represent either numeric elementary
      *> items or numeric literals on which arithmetic may be
      *> performed."
      *> The literal "5" is nonnumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85AENL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9.
       01  B-E PIC X.
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE B = 1 + "5".
           MOVE B TO B-E.
           DISPLAY B-E.
           STOP RUN.
