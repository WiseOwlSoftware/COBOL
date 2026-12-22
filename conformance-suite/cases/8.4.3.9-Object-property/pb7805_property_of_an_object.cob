      *>--- conformance-case
      *> id: pb7805_property_of_an_object
      *> rules: [SR-8.4.3.9.3-2, 2002-SR-8.4.2.9.2-2,
      *>    2014-SR-8.4.2.9.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO SR2 of the object property (2002 and 2014 8.4.2.9.2, 2023
      *> 8.4.3.9.3): "Identifier-1 shall be an object reference". N is
      *> one, and its property BAL holds the 5 moved to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7805K
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N USAGE OBJECT REFERENCE PB7805K.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7805K "NEW" RETURNING N.
           MOVE 5 TO BAL OF N.
           MOVE BAL OF N TO E.
           DISPLAY E.
           STOP RUN.
       END PROGRAM PB7805O.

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
