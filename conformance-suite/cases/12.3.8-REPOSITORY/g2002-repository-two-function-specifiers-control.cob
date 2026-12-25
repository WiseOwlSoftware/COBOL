      *>--- conformance-case
      *> id: g2002-repository-two-function-specifiers-control
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-two-function-specifiers:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RPFONEK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RPFONEK.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RPFTWOK AS "RPFTWOK".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RPFTWOK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPFMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RPFONEK
           FUNCTION RPFONEK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPFMNK.
