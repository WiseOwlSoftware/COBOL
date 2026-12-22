      *>--- conformance-case
      *> id: pb7851-property-same-as-in-a-table
      *> rules: [SR-13.18.42.3-2, 2002-SR-13.16.40.2-2,
      *>    2014-SR-13.18.42.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR2: "The PROPERTY clause shall not be
      *> specified for data items subject to an OCCURS clause."
      *> §2023:13.18.49.4 GR1: "The effect of the SAME AS clause is
      *> as though the data description identified by data-name-1 had
      *> been coded in place of the SAME AS clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> So X is a property item, and it is subject to the OCCURS
      *> clause of E.
      *> The conforming control is
      *> pb7851_property_through_type_and_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP04C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP04C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP04C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP04.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP04C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC 9 PROPERTY.
       01 G.
          05 E OCCURS 3.
             10 X SAME AS S.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP04C.
