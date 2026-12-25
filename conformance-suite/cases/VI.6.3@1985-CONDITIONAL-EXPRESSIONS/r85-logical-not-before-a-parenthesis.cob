      *>--- conformance-case
      *> id: r85-logical-not-before-a-parenthesis
      *> rules: [1985-SR-VI.6.3.2-p3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-logical-not-before-a-parenthesis-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.2: "The logical operators must be preceded by a
      *> space and followed by a space."
      *> A space precedes NOT; none follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85LNBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF NOT(A = 9) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
