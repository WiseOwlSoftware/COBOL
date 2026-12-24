      *>--- conformance-case
      *> id: pb7834-program-literal-numeric
      *> rules: [2002-SR-12.2.7.2-2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb7834-program-literal-numeric-control
      *> source-format: fixed
      *>---
      *> Literal-3 of the program specifier is a numeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7834M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM PB7834P1 AS 12.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7834M1.
