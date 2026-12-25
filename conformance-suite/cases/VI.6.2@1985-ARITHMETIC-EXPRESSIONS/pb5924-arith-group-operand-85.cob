      *>--- conformance-case
      *> id: pb5924-arith-group-operand-85
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-arith-group-operand-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.1: "Those identifiers and literals appearing in
      *> an arithmetic expression must represent either numeric
      *> elementary items or numeric literals on which arithmetic may
      *> be performed."
      *> A group item is an operand. It is no elementary item, though
      *> its only subordinate item is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  G.
           05  GE PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE N = G + 1.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
