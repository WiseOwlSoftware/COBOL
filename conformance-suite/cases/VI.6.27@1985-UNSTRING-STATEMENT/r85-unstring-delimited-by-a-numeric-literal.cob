      *>--- conformance-case
      *> id: r85-unstring-delimited-by-a-numeric-literal
      *> rules: [1985-SR-VI.6.27.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.27.3 SR1: "Literal-1 and literal-2 must be
      *> nonnumeric literals"
      *> The delimiter 5 is a numeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C56.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(12).
       01  A PIC X(4).
       01  B PIC X(4).
       PROCEDURE DIVISION.
       M.
           UNSTRING S DELIMITED BY 5 INTO A B.
           STOP RUN.
