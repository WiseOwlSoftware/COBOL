      *>--- conformance-case
      *> id: pb7851-property-of-a-type-in-superclass
      *> rules: [SR-13.18.42.3-4, 2002-SR-13.16.40.2-4,
      *>    2014-SR-13.18.42.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR4: "The data-name for the subject of the
      *> entry shall not be the same as a property-name defined in a
      *> superclass."
      *> §2023:13.18.57.4 GR1: "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had
      *> been coded in place of the TYPE clause"; its list of
      *> excluded clauses does not name PROPERTY. So the superclass
      *> defines the property X through its item G.
      *> The conforming control is
      *> pb7851_property_through_type_and_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP08C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP08C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP08C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP08.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP08C INHERITS FROM R11PRP08B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP08B.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP08C.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP08B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 X PIC 9 PROPERTY.
       01 G TYPE T.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP08B.
