      *>--- conformance-case
      *> id: r85-arithmetic-right-parenthesis-unmatched
      *> rules: [1985-SR-VI.6.2.3-4, 1985-SR-IV.4.2.1-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-arithmetic-right-parenthesis-unmatched-control
      *>---
      *> §1985:VI.6.2.3 SR4: "An arithmetic expression may only begin
      *> with the symbol '(', '+', '-', an identifier, or a literal and
      *> may only end with a ')', an identifier, or a literal. There
      *> must be a one-to-one correspondence between left and right
      *> parentheses of an arithmetic expression such that each left
      *> parenthesis is to the left of its corresponding right
      *> parenthesis."
      *> The right parenthesis has no left parenthesis.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85ARPU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 99.
       PROCEDURE DIVISION.
       M.
<<         COMPUTE B = A + 1).
           STOP RUN.
