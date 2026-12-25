      *>--- conformance-case
      *> id: g2002-repository-function-numeric-literal-control
      *> rules: [SR-12.3.8.3-2, 2014-SR-12.3.7.2-2, 2002-SR-12.2.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-function-numeric-literal:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RLFUBK AS "12".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RLFUBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLFMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RLFUBK AS "12".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RLFMNBK.
