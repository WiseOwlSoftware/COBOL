      *>--- conformance-case
      *> id: r85-arithmetic-parentheses-in-the-wrong-order-control
      *> rules: [1985-SR-VI.6.2.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.3 SR4: "There must be a one-to-one correspondence
      *> between left and right parentheses of an arithmetic expression
      *> such that each left parenthesis is to the left of its
      *> corresponding right parenthesis."
      *> The control of r85-arithmetic-parentheses-in-the-wrong-order:
      *> the same symbols with each parenthesis in its place.
      *> 3 times 5 is 15.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11PORDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  N PIC 99 VALUE 0.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       M.
           COMPUTE N = (A + 1) * (B + 2).
           MOVE N TO E.
           DISPLAY E.
           STOP RUN.
