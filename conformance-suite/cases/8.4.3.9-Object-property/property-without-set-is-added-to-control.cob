      *>--- conformance-case
      *> id: property-without-set-is-added-to-control
      *> rules: [SR-8.4.3.9.3-4, 2014-SR-8.4.2.9.2-4,
      *>    2002-SR-8.4.2.9.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of property-without-set-is-added-to: PV has both
      *> property methods. It is 4, and 5 after ADD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPADC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PROPADCK
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PROPADCK.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PROPADCK "NEW" RETURNING O.
           MOVE PV OF O TO W.
           DISPLAY W.
           ADD 1 TO PV OF O.
           MOVE PV OF O TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PROPADC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PROPADCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PV PIC 9 VALUE 4 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PROPADCK.
