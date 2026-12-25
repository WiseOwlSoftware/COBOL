      *>--- conformance-case
      *> id: pb7834-program-literal-figurative
      *> rules: [SR-12.3.8.3-2, 2002-SR-12.2.7.2-2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb7834-program-literal-figurative-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.2 SR2 - "and shall not be figurative constants":
      *> ALL "Z" is a figurative constant. The program it would name is
      *> defined above, so the literal is all that is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7834P1 AS "Z".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB7834P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7834M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM PB7834P1 AS ALL "Z".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7834M1.
