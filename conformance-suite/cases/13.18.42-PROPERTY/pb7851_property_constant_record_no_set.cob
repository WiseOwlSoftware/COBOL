      *>--- conformance-case
      *> id: pb7851_property_constant_record_no_set
      *> rules: [SR-13.18.42.3-5, 2014-SR-13.18.42.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.42.3 SR5: a PROPERTY clause in or under a
      *> CONSTANT RECORD shall specify the SET phrase.
      *> §2023:13.18.57.4 GR1: "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had
      *> been coded in place of the TYPE clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> With WITH NO SET the property of a constant record is read
      *> through its get method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP21.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP21C
           PROPERTY X
           PROPERTY Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE R11PRP21C.
       01 R PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP21C "NEW" RETURNING OB.
           MOVE X OF OB TO R.
           DISPLAY "TYPE " R.
           MOVE Y OF OB TO R.
           DISPLAY "SAME AS " R.
           STOP RUN.
       END PROGRAM R11PRP21.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP21C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 X PIC 9 VALUE 4 PROPERTY WITH NO SET.
       01 S PIC 9 VALUE 7 PROPERTY WITH NO SET.
       01 C CONSTANT RECORD.
          05 E TYPE T.
          05 Y SAME AS S.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP21C.
