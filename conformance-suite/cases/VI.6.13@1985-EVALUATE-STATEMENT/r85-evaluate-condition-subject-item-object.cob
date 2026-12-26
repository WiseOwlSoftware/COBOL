      *>--- conformance-case
      *> id: r85-evaluate-condition-subject-item-object
      *> rules: [1985-SR-VI.6.13.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-evaluate-condition-subject-item-object-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.3 SR6a: "Identifiers, literals, or arithmetic
      *> expressions appearing within a selection object must be valid
      *> operands for comparison to the corresponding operand in the
      *> set of selection subjects." The subject is the condition N =
      *> 5, the object the data item M; no relation condition compares
      *> the two.
      *> Fails if only a condition as the object is checked against a
      *> data item as the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVCI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 5.
       01  M PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       P1.
<<         EVALUATE N = 5 WHEN M
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
