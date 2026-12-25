      *>--- conformance-case
      *> id: pb7833-interface-literal-names-nothing-control
      *> rules: [SR-12.3.8.3-9, 2014-SR-12.3.7.2-9, 2002-SR-12.2.7.2-9]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of pb7833-interface-literal-names-nothing:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB7833I1K USING PRM2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRM2.
       END INTERFACE PB7833I1K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M4K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB7833I1K.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7833M4K.
