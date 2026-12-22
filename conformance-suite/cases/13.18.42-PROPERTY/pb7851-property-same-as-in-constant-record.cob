      *>--- conformance-case
      *> id: pb7851-property-same-as-in-constant-record
      *> rules: [SR-13.18.42.3-5, 2014-SR-13.18.42.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR5: a PROPERTY clause in or under a
      *> CONSTANT RECORD shall specify the SET phrase.
      *> §2023:13.18.49.4 GR1: "The effect of the SAME AS clause is
      *> as though the data description identified by data-name-1 had
      *> been coded in place of the SAME AS clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> The conforming control is
      *> pb7851_property_constant_record_no_set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP10.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP10C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE R11PRP10C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP10C "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM R11PRP10.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP10C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC 9 VALUE 1 PROPERTY.
       01 C CONSTANT RECORD.
          05 X SAME AS S.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP10C.
