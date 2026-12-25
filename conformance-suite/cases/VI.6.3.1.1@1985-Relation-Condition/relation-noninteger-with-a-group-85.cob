      *>--- conformance-case
      *> id: relation-noninteger-with-a-group-85
      *> rules: [1985-SR-VI.6.3.1.1.2-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: relation-numeric-with-a-group-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.2 SR3: "A noninteger numeric operand cannot
      *> be compared to a nonnumeric operand." The subject A has a
      *> decimal place, and the nonnumeric operand G is a group item.
      *> Fails if a comparison with a group item, for which rule 2 has
      *> a treatment of its own, is not examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNIGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 1.5.
       01  NC PIC 99 COMP VALUE 15.
       01  I PIC 99 VALUE 15.
       01  G.
           05  G1 PIC XX VALUE "15".
       PROCEDURE DIVISION.
       P1.
<<         IF A = G DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
