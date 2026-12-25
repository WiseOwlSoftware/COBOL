      *>--- conformance-case
      *> id: property-without-set-is-added-to-control
      *> rules: [SR-8.4.3.9.3-4, 2014-SR-8.4.2.9.2-4,
      *>    2002-SR-8.4.2.9.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of property-without-set-is-added-to: the
      *> property has both methods.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108PB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M108PBK
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M108PBK.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE M108PBK "NEW" RETURNING O.
           MOVE PV OF O TO W.
           DISPLAY W.
           ADD 1 TO PV OF O.
           DISPLAY "ADDED".
           STOP RUN.
       END PROGRAM M108PB.

       IDENTIFICATION DIVISION.
       CLASS-ID. M108PBK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PV PIC 9 VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS M108PBK.
