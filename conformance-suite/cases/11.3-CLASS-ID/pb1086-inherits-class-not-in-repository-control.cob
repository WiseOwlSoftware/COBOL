      *>--- conformance-case
      *> id: pb1086-inherits-class-not-in-repository-control
      *> rules: [SR-11.3.3-2, 2014-SR-11.3.2-2, 2002-SR-11.2.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1086-inherits-class-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1086BAK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1086BAK.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1086BDK INHERITS FROM PB1086BAK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1086BAK.
       END CLASS PB1086BDK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1086BMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB1086BMK.
