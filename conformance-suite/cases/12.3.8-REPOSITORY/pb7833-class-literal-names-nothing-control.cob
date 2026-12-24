      *>--- conformance-case
      *> id: pb7833-class-literal-names-nothing-control
      *> rules: [SR-12.3.8.3-6, 2014-SR-12.3.7.2-6, 2002-SR-12.2.7.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of pb7833-class-literal-names-nothing:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7833K1K INHERITS FROM BASE USING PRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PRM.
       END CLASS PB7833K1K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M3K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7833K1K.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7833M3K.
