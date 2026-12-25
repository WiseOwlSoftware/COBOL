      *>--- conformance-case
      *> id: g2002-repository-function-numeric-literal
      *> rules: [SR-12.3.8.3-2, 2014-SR-12.3.7.2-2, 2002-SR-12.2.7.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-function-numeric-literal-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR2 - "shall be alphanumeric literals or
      *> national literals": 12, the literal of the FUNCTION phrase, is
      *> a numeric literal. The unit it would name is defined above, so
      *> the literal is all that is wrong.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RLFUB AS "12".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RLFUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLFMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         FUNCTION RLFUB AS 12.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RLFMNB.
