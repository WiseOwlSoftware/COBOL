      *>--- conformance-case
      *> id: interface-inherits-second-not-in-repository-control
      *> rules: [2002-SR-11.5.2-2, 2014-SR-11.6.2-2, SR-11.6.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of interface-inherits-second-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISRAK.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE ISRAK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISRBK.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE ISRBK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISRCK INHERITS FROM ISRAK ISRBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ISRAK
           INTERFACE ISRBK.
       END INTERFACE ISRCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ISRPK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ISRPK.
