      *>--- conformance-case
      *> id: pb8551-program-literal-names-nothing-control
      *> rules: [SR-12.3.8.3-14, 2014-SR-12.3.7.2-14,
      *>    2002-SR-12.2.7.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb8551-program-literal-names-nothing:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8551P1K.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB8551P1K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8551M1K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB8551P1K.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB8551M1K.
