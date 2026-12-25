      *>--- conformance-case
      *> id: g2002-repository-intrinsic-and-prototype
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-intrinsic-and-prototype-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR1 - "all the specifications for that name
      *> shall be identical": the first specifier of ABS is of the
      *> intrinsic format and the second is not. No program breaks the
      *> rule for an intrinsic-function-name alone: two specifiers of
      *> the intrinsic format are identical, and one of another format
      *> uses the name as a user-defined word, which SR12 forbids.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RPNFN AS "RPNEXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION RPNFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPNMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ABS INTRINSIC
<<         FUNCTION ABS AS "RPNEXT".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPNMN.
