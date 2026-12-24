      *>--- conformance-case
      *> id: pb7833-interface-name-names-nothing
      *> rules: [2002-SR-12.2.7.2-9, 2014-SR-12.3.7.2-9, SR-12.3.8.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7833-interface-name-names-nothing-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> No interface definition and no external repository information
      *> names the interface PB7833IZ.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB7833I1 USING PRM2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRM2.
       END INTERFACE PB7833I1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         INTERFACE PB7833IZ.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7833M4.
