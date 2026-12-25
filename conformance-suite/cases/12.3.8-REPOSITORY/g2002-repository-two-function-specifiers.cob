      *>--- conformance-case
      *> id: g2002-repository-two-function-specifiers
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-two-function-specifiers-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR1 - "all the specifications for that name
      *> shall be identical": the first specifier of RPFONE has no
      *> literal and the second has one.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RPFONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RPFONE.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RPFTWO AS "RPFTWO".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RPFTWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPFMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RPFONE
<<         FUNCTION RPFONE AS "RPFTWO".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPFMN.
