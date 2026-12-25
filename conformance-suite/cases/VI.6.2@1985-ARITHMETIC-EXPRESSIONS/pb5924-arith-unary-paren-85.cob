      *>--- conformance-case
      *> id: pb5924-arith-unary-paren-85
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-arith-unary-paren-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.2: the arithmetic operators "are represented by
      *> specific characters that must be preceded by a space and
      *> followed by a space."
      *> The unary minus sign is followed by a left parenthesis and not
      *> by a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC S9(3) VALUE 5.
       01  M PIC S9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE N = -(M) + 10.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
