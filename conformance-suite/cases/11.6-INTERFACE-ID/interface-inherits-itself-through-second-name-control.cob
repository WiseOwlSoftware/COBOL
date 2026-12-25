      *>--- conformance-case
      *> id: interface-inherits-itself-through-second-name-control
      *> rules: [2002-SR-11.5.2-3, 2014-SR-11.6.2-3, SR-11.6.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of interface-inherits-itself-through-second-name:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICSAK.
       END INTERFACE ICSAK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICSXK INHERITS FROM ICSAK ICSYK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ICSAK
           INTERFACE ICSYK.
       END INTERFACE ICSXK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICSYK INHERITS FROM ICSAK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ICSAK
           INTERFACE ICSXK.
       END INTERFACE ICSYK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ICSPK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ICSPK.
