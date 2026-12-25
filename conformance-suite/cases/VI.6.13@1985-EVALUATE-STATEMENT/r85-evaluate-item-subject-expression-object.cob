      *>--- conformance-case
      *> id: r85-evaluate-item-subject-expression-object
      *> rules: [1985-SR-VI.6.13.3-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-evaluate-item-subject-expression-object-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.3 SR6a: "Identifiers, literals, or arithmetic
      *> expressions appearing within a selection object must be valid
      *> operands for comparison to the corresponding operand in the set
      *> of selection subjects."
      *> The object is an arithmetic expression and the subject X an
      *> alphanumeric item: "If one of the operands is specified as
      *> numeric, it must be an integer data item or an integer literal"
      *> (§1985:VI.6.3.1.1.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVXE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1.
       01  I PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
<<         EVALUATE X WHEN N + 1
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
