      *>--- conformance-case
      *> id: g2-exit-raising-last-method-outside-decl-ok
      *> rules: [2002-SR-14.8.13.2-6, 2014-SR-14.9.13.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2-exit-raising-last-method-outside-decl:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2EXN62C-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D1-P.
           EXIT METHOD RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M-S SECTION.
       MS-P.
           EXIT METHOD.
       END METHOD M1.
       END OBJECT.
       END CLASS G2EXN62C-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN62D-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2EXN62C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2EXN62C-C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2EXN62C-C "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "M1 RETURNED".
           STOP RUN.
       END PROGRAM G2EXN62D-C.
