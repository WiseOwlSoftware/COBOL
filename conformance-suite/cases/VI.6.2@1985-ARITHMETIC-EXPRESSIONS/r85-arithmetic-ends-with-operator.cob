      *>--- conformance-case
      *> id: r85-arithmetic-ends-with-operator
      *> rules: [1985-SR-VI.6.2.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-arithmetic-ends-with-operator-control
      *>---
      *> §1985:VI.6.2.3 SR4: "An arithmetic expression may only begin
      *> with the symbol '(', '+', '-', an identifier, or a literal and
      *> may only end with a ')', an identifier, or a literal. There
      *> must be a one-to-one correspondence between left and right
      *> parentheses of an arithmetic expression such that each left
      *> parenthesis is to the left of its corresponding right
      *> parenthesis."
      *> The expression ends with a plus sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85AEWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 99.
       PROCEDURE DIVISION.
       M.
<<         COMPUTE B = A +.
           STOP RUN.
