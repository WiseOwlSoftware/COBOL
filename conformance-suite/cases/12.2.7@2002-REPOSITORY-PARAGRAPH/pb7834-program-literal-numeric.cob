      *>--- conformance-case
      *> id: pb7834-program-literal-numeric
      *> rules: [2002-SR-12.2.7.2-2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb7834-program-literal-numeric-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.2 SR2 - "shall be alphanumeric literals or
      *> national literals": 12 is a numeric literal. The program it
      *> would name is defined above, so the literal is all that is
      *> wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7834P1 AS "12".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB7834P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7834M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM PB7834P1 AS 12.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7834M1.
