      *>--- conformance-case
      *> id: pb7891-property-brought-into-a-method-by-type
      *> rules: [SR-13.18.42.3-1, 2002-SR-13.16.40.2-1,
      *>    2014-SR-13.18.42.2-1, GR-13.18.57.4-1,
      *>    2002-GR-13.16.55.3-1, 2014-GR-13.18.57.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> §2023:13.18.42.3 SR1: "The PROPERTY clause may be specified
      *> only in the working-storage section of a factory definition or
      *> an instance definition." The type is declared there, and G has
      *> the property there; K has M, and its clause (§2023:13.18.57.4
      *> GR1), in the linkage section of a method.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7891I INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 M PIC 9 PROPERTY.
       01 G TYPE T.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K TYPE T.
       PROCEDURE DIVISION USING K.
       SHOW-PARA.
           DISPLAY M OF K.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB7891I.
