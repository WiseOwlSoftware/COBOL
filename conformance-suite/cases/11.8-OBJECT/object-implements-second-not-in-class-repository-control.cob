      *>--- conformance-case
      *> id: object-implements-second-not-in-class-repository-control
      *> rules: [2002-SR-11.7.2-1, 2014-SR-11.8.2-1, SR-11.8.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> object-implements-second-not-in-class-repository: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. OISRAK.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE OISRAK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. OISRBK.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE OISRBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. OISRCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE OISRAK
           INTERFACE OISRBK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS OISRAK OISRBK.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "MB".
       END METHOD MB.
       END OBJECT.
       END CLASS OISRCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OISRMK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM OISRMK.
