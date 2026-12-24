      *>--- conformance-case
      *> id: pb7833-function-literal-names-nothing-control
      *> rules: [SR-12.3.8.3-10, 2014-SR-12.3.7.2-10,
      *>    2002-SR-12.2.7.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb7833-function-literal-names-nothing:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7833F1K.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION PB7833F1K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M1K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7833F1K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7833M1K.
