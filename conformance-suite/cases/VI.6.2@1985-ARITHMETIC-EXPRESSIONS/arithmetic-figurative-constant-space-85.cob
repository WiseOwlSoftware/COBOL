      *>--- conformance-case
      *> id: arithmetic-figurative-constant-space-85
      *> rules: [1985-SR-VI.6.2.1-p1, 1985-SR-VI.6.2.1-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: arithmetic-figurative-constant-space-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.1: "An arithmetic expression can be an identifier
      *> of a numeric elementary item, a numeric literal, the figurative
      *> constant ZERO (ZEROS, ZEROES)". SPACE is another figurative
      *> constant. A compiler that takes every figurative constant, or
      *> takes SPACE as 0, accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9.
       01  B-E PIC X.
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE B = 1 + SPACE.
           MOVE B TO B-E.
           DISPLAY B-E.
           STOP RUN.
