      *>--- conformance-case
      *> id: pb7805-property-of-an-elementary-item
      *> rules: [SR-8.4.3.9.3-2, 2002-SR-8.4.2.9.2-2,
      *>    2014-SR-8.4.2.9.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7805-property-of-an-elementary-item-control
      *>---
      *> ISO SR2 of the object property (2002 and 2014 8.4.2.9.2, 2023
      *> 8.4.3.9.3): "Identifier-1 shall be an object reference". N is
      *> a numeric data item; BAL is a property of the class the
      *> REPOSITORY paragraph names. pb7805_property_of_an_object is
      *> the program with an object reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7805K
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  W PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE BAL OF N TO W.
           STOP RUN.
       END PROGRAM PB7805N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB7805K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BAL PIC 9(4) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB7805K.
