      *>--- conformance-case
      *> id: r85-logical-or-after-a-parenthesis
      *> rules: [1985-SR-VI.6.3.2-p3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-logical-or-after-a-parenthesis-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.2: "The logical operators must be preceded by a
      *> space and followed by a space."
      *> No space precedes OR; one follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85LOAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF (A = 9)OR (B = 2) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
