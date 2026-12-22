      *>--- conformance-case
      *> id: pb7822_literal_exponent_past_the_composite
      *> rules: [2002-SR-14.8.40.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7822. The composite of operands is the operands
      *> superimposed "aligned on their decimal points" and has at
      *> most 31 digits (2002 14.6.6 SR2a). At 2002 a floating-point
      *> literal is one of them, at the positions of its value: "the
      *> algebraic product of the value of its significand and the
      *> quantity derived by raising ten to the power of the
      *> exponent" (8.3.1.2.2.2 rule 5). 1.0E-100 ends 101 places
      *> after the point, so with S the composite has 106 digits:
      *> refused at 2002. From 2014 such a literal is no part of the
      *> composite (2014 14.7.6 item 2 b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7822A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC 9(5) VALUE 7.
       PROCEDURE DIVISION.
       P0.
           SUBTRACT 1.0E-100 FROM S
           DISPLAY S
           STOP RUN.
