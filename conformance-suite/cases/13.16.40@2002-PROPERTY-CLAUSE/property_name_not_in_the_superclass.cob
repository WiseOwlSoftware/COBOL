      *>--- conformance-case
      *> id: property_name_not_in_the_superclass
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR4: "The data-name for the subject of the
      *> entry shall not be the same as a property-name defined in a
      *> superclass."
      *> The control of 2002-SR-13_16_40_2-4: the same program with the
      *> violation removed (the property of the subclass has a name of
      *> its own).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C127.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5C127.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5C128.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9 PROPERTY.
       END OBJECT.
       END CLASS C5C128.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5C129 INHERITS FROM C5C128.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C5C128.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL2 PIC 9 PROPERTY.
       END OBJECT.
       END CLASS C5C129.
