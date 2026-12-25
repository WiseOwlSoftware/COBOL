      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-2-ok
      *> rules: [2002-SR-14.7.2.2-2, 2014-SR-14.8.2.2-2,
      *>    GR-14.8.3.3-2, 2014-SR-14.8.2.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_7_2_2-2: the receiving item is described
      *> for objects of the class, and gets the object.
       IDENTIFICATION DIVISION.
       CLASS-ID. A26COC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LS-R.
           INVOKE SELF "NEW" RETURNING LS-R.
       END METHOD MAKE.
       END FACTORY.
       END CLASS A26COC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26COM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A26COC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-F USAGE OBJECT REFERENCE FACTORY OF A26COC.
       01 R-O USAGE OBJECT REFERENCE A26COC.
       PROCEDURE DIVISION.
           INVOKE A26COC "MAKE" RETURNING R-O.
           IF R-O = NULL DISPLAY "NULL" ELSE DISPLAY "OBJECT" END-IF.
           GOBACK.
       END PROGRAM A26COM.
