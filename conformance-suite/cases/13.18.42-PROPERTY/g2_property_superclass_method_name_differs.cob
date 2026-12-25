      *>--- conformance-case
      *> id: g2_property_superclass_method_name_differs
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of g2-property-superclass-method-name-refused: the
      *> property of the subclass is Q2, not the property-name Q that a
      *> method of the superclass defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRS3C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRMSC
           PROPERTY Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE G2PRMSC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2PRMSC "NEW" RETURNING S
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM G2PRS3C.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRMBC INHERITS FROM BASE.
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
       METHOD-ID. GET PROPERTY Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-Q PIC 9.
       PROCEDURE DIVISION RETURNING LS-Q.
       Q-PARA.
           MOVE V TO LS-Q.
       END METHOD.
       END OBJECT.
       END CLASS G2PRMBC.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRMSC INHERITS FROM G2PRMBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRMBC.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q2 PIC 9 VALUE 2 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2PRMSC.
