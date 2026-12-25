      *>--- conformance-case
      *> id: factory-implements-second-not-in-class-repository-control
      *> rules: [2002-SR-11.3.2-1, 2014-SR-11.4.2-1, SR-11.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> factory-implements-second-not-in-class-repository: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FISRAK.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE FISRAK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FISRBK.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE FISRBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. FISRCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE FISRAK
           INTERFACE FISRBK.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS FISRAK FISRBK.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "MB".
       END METHOD MB.
       END FACTORY.
       END CLASS FISRCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FISRMK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FISRMK.
