      *>--- conformance-case
      *> id: g2002-repository-function-names-nothing
      *> rules: [SR-12.3.8.3-10, 2014-SR-12.3.7.2-10,
      *>    2002-SR-12.2.7.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-function-names-nothing-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR10 - "the name of a function definition
      *> specified previously in this compilation group": the specifier
      *> has no literal, and RNFNONE names no function of the
      *> compilation group or of the external repository.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RNFUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RNFUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNFMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         FUNCTION RNFNONE.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RNFMNB.
