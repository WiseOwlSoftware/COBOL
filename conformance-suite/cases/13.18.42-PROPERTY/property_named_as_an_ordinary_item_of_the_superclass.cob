      *>--- conformance-case
      *> id: property_named_as_an_ordinary_item_of_the_superclass
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR4 (§2014:13.18.42.2 SR4, §2002:13.16.40.2
      *> SR4): "The data-name for the subject of the entry shall not be
      *> the same as a property-name defined in a superclass." V of the
      *> superclass POIA has no PROPERTY clause, and no method makes it
      *> a property: it is a data-name of POIA alone, and the V of POIB
      *> may be a property. The object has both items: the property is
      *> the 2 of POIB, and the method of POIA shows its own 1. Fails if
      *> the names of all data items of a superclass are refused, or if
      *> the two items share their storage.
       IDENTIFICATION DIVISION.
       CLASS-ID. POIA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X VALUE "1".
       PROCEDURE DIVISION.
       METHOD-ID. SHOWV.
       PROCEDURE DIVISION.
       MP.
           DISPLAY "V OF POIA " V.
       END METHOD SHOWV.
       END OBJECT.
       END CLASS POIA.
       IDENTIFICATION DIVISION.
       CLASS-ID. POIB INHERITS FROM POIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS POIA.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X VALUE "2" PROPERTY.
       END OBJECT.
       END CLASS POIB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS POIB
           PROPERTY V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE POIB.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE POIB "NEW" RETURNING O.
           MOVE V OF O TO W.
           DISPLAY "PROPERTY V " W.
           INVOKE O "SHOWV".
           STOP RUN.
       END PROGRAM POIM.
