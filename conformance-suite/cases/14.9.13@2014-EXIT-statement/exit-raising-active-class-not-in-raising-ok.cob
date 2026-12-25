      *>--- conformance-case
      *> id: exit-raising-active-class-not-in-raising-ok
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of exit-raising-active-class-not-in-raising:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXACN-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS EXACN-C
           CLASS EXACNO-C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING EXACN-C.
       M-P.
           SET X TO SELF.
           IF W = "Y"
               EXIT METHOD RAISING X
           END-IF.
           DISPLAY "IN M1".
       END METHOD M1.
       END OBJECT.
       END CLASS EXACN-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXACNO-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXACNO-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXACND-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXACN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE EXACN-C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE EXACN-C "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM EXACND-C.
