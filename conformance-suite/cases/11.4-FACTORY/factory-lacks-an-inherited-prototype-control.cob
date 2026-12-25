      *>--- conformance-case
      *> id: factory-lacks-an-inherited-prototype-control
      *> rules: [2002-SR-11.3.2-2, 2014-SR-11.4.2-2, SR-11.4.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of factory-lacks-an-inherited-prototype: the
      *> factory has the inherited method too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLIMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FLICK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE FLICK "MB"
           INVOKE FLICK "MA"
           STOP RUN.
       END PROGRAM FLIMK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FLIAK.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE FLIAK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FLIBK INHERITS FROM FLIAK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE FLIAK.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE FLIBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. FLICK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE FLIBK.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS FLIBK.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "MB".
       END METHOD MB.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       END FACTORY.
       END CLASS FLICK.
