      *>--- conformance-case
      *> id: method-of-an-indirect-superclass-without-override-control
      *> rules: [SR-11.7.3-4, 2014-SR-11.7.2-4, 2002-SR-11.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> method-of-an-indirect-superclass-without-override: the
      *> OVERRIDE phrase is specified.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28KA INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "FIRST".
       END METHOD M.
       END OBJECT.
       END CLASS M28KA.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28KB INHERITS M28KA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28KA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SECOND".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS M28KB.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28KC INHERITS M28KB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28KB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "THIRD".
       END METHOD M.
       END OBJECT.
       END CLASS M28KC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28KM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28KC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M28KC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE M28KC "NEW" RETURNING O
           INVOKE O "M"
           STOP RUN.
       END PROGRAM M28KM.
