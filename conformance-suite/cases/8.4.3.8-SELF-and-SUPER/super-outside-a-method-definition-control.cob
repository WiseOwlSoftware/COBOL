      *>--- conformance-case
      *> id: super-outside-a-method-definition-control
      *> rules: [SR-8.4.3.8.3-1, 2014-SR-8.4.2.8.2-1,
      *>    2002-SR-8.4.2.8.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of super-outside-a-method-definition: the program
      *> invokes a method, and SUPER stands in that method only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPOUTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPSBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE SUPSBC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SUPSBC "NEW" RETURNING O
           INVOKE O "GO-UP"
           STOP RUN.
       END PROGRAM SUPOUTC.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPSAC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SHOW OF THE SUPERCLASS"
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS SUPSAC.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPSBC INHERITS FROM SUPSAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPSAC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GO-UP.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SUPER "SHOW"
           GOBACK.
       END METHOD GO-UP.
       END OBJECT.
       END CLASS SUPSBC.
