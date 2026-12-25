*>--- conformance-case
*> id: property_in_a_constant_record_with_no_set
*> rules: [SR-13.18.42.3-5, 2014-SR-13.18.42.2-5]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:13.18.42.3 SR5: "If the PROPERTY clause is specified in
*> a data item described with the CONSTANT RECORD clause, or in
*> any data item subordinate to a data item described with the
*> CONSTANT RECORD clause, the SET phrase shall be specified."
*> The control of pb1273-property-constant-record-without-no-set:
*> the same program with the violation removed (the clause says
*> WITH NO SET).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C130.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C5C131.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE C5C131.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE C5C131 "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM C5C130.

       IDENTIFICATION DIVISION.
       CLASS-ID. C5C131 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 N PIC 9 VALUE 1 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS C5C131.
