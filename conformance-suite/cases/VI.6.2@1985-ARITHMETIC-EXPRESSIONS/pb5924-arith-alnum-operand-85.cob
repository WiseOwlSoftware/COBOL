      *>--- conformance-case
      *> id: pb5924-arith-alnum-operand-85
      *> rules: [1985-SR-VI.6.2.1-p2, 1985-SR-VI.6.2.1-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-arith-alnum-operand-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.1: "Those identifiers and literals appearing in
      *> an arithmetic expression must represent either numeric
      *> elementary items or numeric literals on which arithmetic may
      *> be performed."
      *> An alphanumeric item is an operand of the arithmetic
      *> expression in a relation condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AX PIC X(3) VALUE "001".
       01  NX PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       P1.
<<         IF AX + 1 = 2 DISPLAY "Y" ELSE DISPLAY "N".
           STOP RUN.
