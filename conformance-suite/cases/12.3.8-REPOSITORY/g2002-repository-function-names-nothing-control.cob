      *>--- conformance-case
      *> id: g2002-repository-function-names-nothing-control
      *> rules: [SR-12.3.8.3-10, 2014-SR-12.3.7.2-10,
      *>    2002-SR-12.2.7.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-function-names-nothing:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RNFUBK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RNFUBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNFMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RNFUBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RNFMNBK.
