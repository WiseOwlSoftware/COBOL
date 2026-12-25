      *>--- conformance-case
      *> id: relation-of-expressions-without-a-variable-85
      *> rules: [1985-SR-VI.6.3.1.1-p3]
      *> flag: {kind: syntax, at: [85]}
      *> control: relation-of-expressions-without-a-variable-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "The relation condition must contain at least
      *> one reference to a variable." The subject is an arithmetic
      *> expression of two literals and the object a literal. Fails if
      *> an arithmetic expression passes for a variable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELEXPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
<<         IF 1 + 1 = 2 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
