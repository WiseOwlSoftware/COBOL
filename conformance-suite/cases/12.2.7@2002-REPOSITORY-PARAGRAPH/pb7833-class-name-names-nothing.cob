      *>--- conformance-case
      *> id: pb7833-class-name-names-nothing
      *> rules: [2002-SR-12.2.7.2-6, 2014-SR-12.3.7.2-6, SR-12.3.8.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7833-class-name-names-nothing-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> No class definition and no external repository information names
      *> the class PB7833KZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7833K1 INHERITS FROM BASE USING PRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PRM.
       END CLASS PB7833K1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         CLASS PB7833KZ.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7833M3.
