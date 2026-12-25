      *>--- conformance-case
      *> id: object-lacks-an-inherited-prototype-control
      *> rules: [2002-SR-11.7.2-2, 2014-SR-11.8.2-2, SR-11.8.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of object-lacks-an-inherited-prototype: the
      *> object has the inherited method too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OLIMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OLICK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OLICK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE OLICK "NEW" RETURNING O
           INVOKE O "MB"
           INVOKE O "MA"
           STOP RUN.
       END PROGRAM OLIMK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. OLIAK.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE OLIAK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. OLIBK INHERITS FROM OLIAK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE OLIAK.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE OLIBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. OLICK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE OLIBK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS OLIBK.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "MB".
       END METHOD MB.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       END OBJECT.
       END CLASS OLICK.
