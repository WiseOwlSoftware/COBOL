      *>--- conformance-case
      *> id: property-without-get-is-added-to-control
      *> rules: [SR-8.4.3.9.3-3, 2014-SR-8.4.2.9.2-3,
      *>    2002-SR-8.4.2.9.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of property-without-get-is-added-to: the property
      *> has both methods, and 7 + 1 is 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPADDC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PROPADDL
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PROPADDL.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PROPADDL "NEW" RETURNING O.
           MOVE 7 TO PV OF O.
           ADD 1 TO PV OF O.
           DISPLAY "ADDED".
           MOVE PV OF O TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PROPADDC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PROPADDL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PV PIC 9 VALUE 0 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PROPADDL.
