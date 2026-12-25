      *>--- conformance-case
      *> id: pb7806-class-inherits-itself-cites-2002-control
      *> rules: [2002-SR-11.2.2-3, 2014-SR-11.3.2-3, SR-11.3.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb7806-class-inherits-itself-cites-2002:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7806SK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB7806SK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806SMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7806SMK.
