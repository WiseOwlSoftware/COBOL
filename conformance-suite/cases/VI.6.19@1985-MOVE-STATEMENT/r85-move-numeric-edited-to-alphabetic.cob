      *>--- conformance-case
      *> id: r85-move-numeric-edited-to-alphabetic
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-move-numeric-edited-to-alphabetic-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR3b: "A numeric literal, the figurative
      *> constant ZERO, a numeric data item, or a numeric edited data
      *> item must not be moved to an alphabetic data item." GR6, table
      *> 1, says No.
      *> A numeric edited item is moved to an alphabetic item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MDA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC A(3).
       01  E PIC ZZ9 VALUE " 12".
       01  X PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       P1.
<<         MOVE E TO A.
           DISPLAY G.
           STOP RUN.
