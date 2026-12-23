      *>--- conformance-case
      *> id: pb7851-property-type-of-active-class
      *> rules: [SR-13.18.42.3-6, 2014-SR-13.18.42.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR6: "The PROPERTY clause shall not be
      *> specified for data items of usage object reference described
      *> with an ACTIVE-CLASS phrase."
      *> §2023:13.18.57.4 GR1: "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had
      *> been coded in place of the TYPE clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> O is therefore described with the ACTIVE-CLASS phrase.
      *> COBOL-2002 has no such rule:
      *> pb7851_property_type_of_active_class_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP11.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP11C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP11C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP11C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP11.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP11C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 O TYPE T PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP11C.
