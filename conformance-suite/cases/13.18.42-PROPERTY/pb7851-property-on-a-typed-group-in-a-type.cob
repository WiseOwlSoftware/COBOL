      *>--- conformance-case
      *> id: pb7851-property-on-a-typed-group-in-a-type
      *> rules: [SR-13.18.42.3-3, 2002-SR-13.16.40.2-3,
      *>    2014-SR-13.18.42.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR3: "The PROPERTY clause may be specified
      *> only for an elementary item whose name does not require
      *> qualification for uniqueness of reference."
      *> §2023:13.18.57.4 GR2 a) makes H, a member of the type T
      *> described with the group type U, a group.
      *> The conforming control is
      *> pb7851_property_through_type_and_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP02C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP02C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP02C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP02.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP02C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U TYPEDEF.
          05 X PIC X.
       01 T TYPEDEF.
          05 H TYPE U PROPERTY.
       01 G TYPE T.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP02C.
