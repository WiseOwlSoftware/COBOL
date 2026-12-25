      *>--- conformance-case
      *> id: relation-comp-item-with-a-group-85
      *> rules: [1985-GR-VI.6.3.1.1.2-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: relation-numeric-with-a-group-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.2: "Numeric and nonnumeric operands may be
      *> compared only when their usage is the same." The subject NC is
      *> COMP, and the item of the group G is DISPLAY. Fails if the
      *> usage is examined only where both operands are elementary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCOGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 1.5.
       01  NC PIC 99 COMP VALUE 15.
       01  I PIC 99 VALUE 15.
       01  G.
           05  G1 PIC XX VALUE "15".
       PROCEDURE DIVISION.
       P1.
<<         IF NC = G DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
