      *>--- conformance-case
      *> id: exit-raising-active-class-factory-differs-ok
      *> rules: [2014-SR-14.9.13.2-5]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> The control of exit-raising-active-class-factory-differs:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXACF-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS EXACF-C
           CLASS EXACFO-C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING EXACF-C.
       M-P.
           SET X TO SELF.
           IF W = "Y"
               EXIT METHOD RAISING X
           END-IF.
           DISPLAY "IN M1".
       END METHOD M1.
       END OBJECT.
       END CLASS EXACF-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXACFO-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXACFO-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXACFD-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXACF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE EXACF-C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE EXACF-C "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM EXACFD-C.
