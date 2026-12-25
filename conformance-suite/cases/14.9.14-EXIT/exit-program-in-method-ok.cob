      *>--- conformance-case
      *> id: exit-program-in-method-ok
      *> rules: [2002-SR-14.8.13.2-7, 2014-SR-14.9.13.2-7,
      *>    SR-14.9.14.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of exit-program-in-method:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXPGMMC-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "IN M1".
           EXIT METHOD.
       END METHOD M1.
       END OBJECT.
       END CLASS EXPGMMC-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPGMMD-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXPGMMC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE EXPGMMC-C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE EXPGMMC-C "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM EXPGMMD-C.
