      *>--- conformance-case
      *> id: pb7851-property-same-as-named-in-superclass
      *> rules: [SR-13.18.42.3-4, 2002-SR-13.16.40.2-4,
      *>    2014-SR-13.18.42.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR4: "The data-name for the subject of the
      *> entry shall not be the same as a property-name defined in a
      *> superclass."
      *> §2023:13.18.49.4 GR1: "The effect of the SAME AS clause is
      *> as though the data description identified by data-name-1 had
      *> been coded in place of the SAME AS clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> The conforming control is
      *> pb7851_property_through_type_and_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP07C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP07C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP07C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP07.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP07C INHERITS FROM R11PRP07B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP07B.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC 9 PROPERTY.
       01 X SAME AS S.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP07C.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP07B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP07B.
