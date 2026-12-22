      *>--- conformance-case
      *> id: pb7851-property-of-a-type-with-get-method
      *> rules: [SR-11.7.3-5, 2002-SR-11.6.2-5, 2014-SR-11.7.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:11.7.3 SR5: "If property-name-1 is specified as a
      *> data-name in the working-storage section of the containing
      *> object definition, the PROPERTY clause shall not be
      *> specified in the data description entry of that data-name."
      *> §2023:13.18.57.4 GR1: "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had
      *> been coded in place of the TYPE clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> The conforming control is
      *> pb7851_property_through_type_and_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP12C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP12C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP12C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP12.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP12C INHERITS FROM BASE.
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
       METHOD-ID. GET PROPERTY X.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9.
       PROCEDURE DIVISION RETURNING L.
       P1.
           MOVE 1 TO L.
       END METHOD.
       END OBJECT.
       END CLASS R11PRP12C.
