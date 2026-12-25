      *>--- conformance-case
      *> id: property_not_named_as_a_set_method_of_the_superclass
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> property-named-as-a-set-method-of-the-superclass: the
      *> property of the subclass is Q2, not the property-name Q that
      *> the SET PROPERTY method of the superclass defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSETSMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PSETSSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE PSETSSC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PSETSSC "NEW" RETURNING S
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSETSMC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PSETSBC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-Q PIC 9.
       PROCEDURE DIVISION USING LS-Q.
       Q-PARA.
           MOVE LS-Q TO V.
       END METHOD.
       END OBJECT.
       END CLASS PSETSBC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PSETSSC INHERITS FROM PSETSBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PSETSBC.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q2 PIC 9 VALUE 2 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PSETSSC.
