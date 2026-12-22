      *>--- conformance-case
      *> id: pb7851-property-on-a-typed-group
      *> rules: [SR-13.18.42.3-3, 2002-SR-13.16.40.2-3,
      *>    2014-SR-13.18.42.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR3: "The PROPERTY clause may be specified
      *> only for an elementary item whose name does not require
      *> qualification for uniqueness of reference."
      *> §2023:13.18.57.4 GR2 a): where type-name-1 describes a group
      *> item, "the subject of the entry is a group". So G is no
      *> elementary item.
      *> The conforming control is
      *> pb7851_property_through_type_and_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP01C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP01C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP01C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP01.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP01C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 X PIC X.
       01 G TYPE T PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP01C.
