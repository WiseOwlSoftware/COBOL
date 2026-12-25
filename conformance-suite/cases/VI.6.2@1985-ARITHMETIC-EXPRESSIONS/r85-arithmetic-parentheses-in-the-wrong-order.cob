      *>--- conformance-case
      *> id: r85-arithmetic-parentheses-in-the-wrong-order
      *> rules: [1985-SR-VI.6.2.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-arithmetic-parentheses-in-the-wrong-order-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.3 SR4: "There must be a one-to-one correspondence
      *> between left and right parentheses of an arithmetic expression
      *> such that each left parenthesis is to the left of its
      *> corresponding right parenthesis."
      *> There is one left and one right parenthesis, and the left one
      *> is to the right of the other. Every pair of symbols that stand
      *> together is one that table 1 permits. Fails if the parentheses
      *> are counted and not matched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11PORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  N PIC 99 VALUE 0.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       M.
<<         COMPUTE N = A + 1) * (B + 2.
           MOVE N TO E.
           DISPLAY E.
           STOP RUN.
