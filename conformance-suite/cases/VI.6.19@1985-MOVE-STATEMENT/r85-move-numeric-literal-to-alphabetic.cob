      *>--- conformance-case
      *> id: r85-move-numeric-literal-to-alphabetic
      *> rules: [1985-GR-VI.6.19.4-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-move-numeric-literal-to-alphabetic-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR3b: "A numeric literal, the figurative
      *> constant ZERO, a numeric data item, or a numeric edited data
      *> item must not be moved to an alphabetic data item."
      *> A numeric literal is moved to an alphabetic item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MLA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC A(3).
       PROCEDURE DIVISION.
       P1.
<<         MOVE 5 TO A.
           DISPLAY "[" G "]".
           STOP RUN.
