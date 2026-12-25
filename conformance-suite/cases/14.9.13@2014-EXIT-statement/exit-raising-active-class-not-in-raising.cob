      *>--- conformance-case
      *> id: exit-raising-active-class-not-in-raising
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    2014-SR-14.9.17.2-4]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: exit-raising-active-class-not-in-raising-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR5 (§2002:14.8.13.2 SR5): where identifier-1
      *> is described with ACTIVE-CLASS, the class of the object
      *> containing the EXIT statement is to be in the RAISING phrase of
      *> the procedure division header. The phrase names another class,
      *> which is no superclass of it. The control's phrase names the
      *> containing class. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXACN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS EXACN
           CLASS EXACNO.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING EXACNO.
       M-P.
           SET X TO SELF.
           IF W = "Y"
<<             EXIT METHOD RAISING X
           END-IF.
           DISPLAY "IN M1".
       END METHOD M1.
       END OBJECT.
       END CLASS EXACN.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXACNO INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXACNO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXACND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXACN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE EXACN.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE EXACN "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM EXACND.
