      *>--- conformance-case
      *> id: exit-program-in-method
      *> rules: [2002-SR-14.8.13.2-7, 2014-SR-14.9.13.2-7,
      *>    SR-14.9.14.3-7]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: exit-program-in-method-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR7 (§2002:14.8.13.2 SR7): "An EXIT PROGRAM
      *> statement may be specified only in a program procedure
      *> division." This one stands in a method. The control writes EXIT
      *> METHOD. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXPGMMC INHERITS FROM BASE.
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
<<         EXIT PROGRAM.
       END METHOD M1.
       END OBJECT.
       END CLASS EXPGMMC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPGMMD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXPGMMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE EXPGMMC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE EXPGMMC "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM EXPGMMD.
