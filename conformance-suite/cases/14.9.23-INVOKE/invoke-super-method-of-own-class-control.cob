      *>--- conformance-case
      *> id: invoke-super-method-of-own-class-control
      *> rules: [2002-SR-14.8.22.2-4, 2014-SR-14.9.22.2-4,
      *>    SR-14.9.23.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of invoke-super-method-of-own-class: the same
      *> program with SELF for SUPER.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVSUOWX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OLD.
       PROCEDURE DIVISION.
           DISPLAY "OLD".
       END METHOD OLD.
       END OBJECT.
       END CLASS INVSUOWX.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVSUOWY INHERITS FROM INVSUOWX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVSUOWX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OWN.
       PROCEDURE DIVISION.
           DISPLAY "OWN".
       END METHOD OWN.
       METHOD-ID. GO-ON.
       PROCEDURE DIVISION.
           INVOKE SUPER "OLD".
           INVOKE SELF "OWN".
       END METHOD GO-ON.
       END OBJECT.
       END CLASS INVSUOWY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVSUOWC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVSUOWY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE INVSUOWY.
       PROCEDURE DIVISION.
           INVOKE INVSUOWY "NEW" RETURNING O.
           INVOKE O "GO-ON".
           STOP RUN.
       END PROGRAM INVSUOWC.
