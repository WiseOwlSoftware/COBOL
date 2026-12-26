      *>--- conformance-case
      *> id: r85-evaluate-true-subject-literal-object
      *> rules: [1985-SR-VI.6.13.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-evaluate-true-subject-literal-object-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.3 SR6a: "Identifiers, literals, or arithmetic
      *> expressions appearing within a selection object must be valid
      *> operands for comparison to the corresponding operand in the
      *> set of selection subjects." The subject is the word TRUE, the
      *> object a literal; no relation condition compares the two.
      *> Fails if TRUE as the subject is taken as the number 1, or if
      *> an object is checked against a condition as the subject only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 5.
       01  M PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       P1.
<<         EVALUATE TRUE WHEN 5
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
