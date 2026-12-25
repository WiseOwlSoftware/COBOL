      *>--- conformance-case
      *> id: g2002-repository-intrinsic-and-prototype-control
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-intrinsic-and-prototype:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RPNFNK AS "RPNEXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RPNFNK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPNMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ABS INTRINSIC
           FUNCTION ABS INTRINSIC.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPNMNK.
