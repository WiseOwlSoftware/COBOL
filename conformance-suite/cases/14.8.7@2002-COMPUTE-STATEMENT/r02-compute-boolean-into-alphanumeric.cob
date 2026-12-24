      *>--- conformance-case
      *> id: r02-compute-boolean-into-alphanumeric
      *> rules: [2002-SR-14.8.7.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.7.2 SR2: "Identifier-2 shall reference an
      *> elementary boolean data item."
      *> The expression is a boolean expression and R is an
      *> alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02BA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 1(4) VALUE B"1010".
       01  B PIC 1(4) VALUE B"0110".
       01  R PIC X(4).
       PROCEDURE DIVISION.
       M.
           COMPUTE R = A B-AND B.
           STOP RUN.
