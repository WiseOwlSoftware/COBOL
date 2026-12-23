      *>--- conformance-case
      *> id: pb7851-property-of-a-type-in-two-groups
      *> rules: [SR-13.18.42.3-3, 2002-SR-13.16.40.2-3,
      *>    2014-SR-13.18.42.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR3: "The PROPERTY clause may be specified
      *> only for an elementary item whose name does not require
      *> qualification for uniqueness of reference."
      *> §2023:13.18.57.4 GR1: "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had
      *> been coded in place of the TYPE clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> X is an item of G and an item of H, so a reference to it
      *> needs a qualifier.
      *> The conforming control is
      *> pb7851_property_through_type_and_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP05C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP05C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP05C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP05.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP05C INHERITS FROM BASE.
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
       01 H TYPE T.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP05C.
