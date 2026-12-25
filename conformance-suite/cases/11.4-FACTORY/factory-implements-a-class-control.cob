      *>--- conformance-case
      *> id: factory-implements-a-class-control
      *> rules: [2002-SR-11.3.2-1, 2014-SR-11.4.2-1, SR-11.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of factory-implements-a-class: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FICKK.
       END INTERFACE FICKK.
       IDENTIFICATION DIVISION.
       CLASS-ID. FICCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE FICKK.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS FICKK.
       END FACTORY.
       END CLASS FICCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FICMK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FICMK.
