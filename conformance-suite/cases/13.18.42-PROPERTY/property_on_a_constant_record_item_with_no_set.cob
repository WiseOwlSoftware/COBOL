      *>--- conformance-case
      *> id: property_on_a_constant_record_item_with_no_set
      *> rules: [SR-13.18.42.3-5, 2014-SR-13.18.42.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR5: "If the PROPERTY clause is specified in
      *> a data item described with the CONSTANT RECORD clause, or in
      *> any data item subordinate to a data item described with the
      *> CONSTANT RECORD clause, the SET phrase shall be specified."
      *> The control of property-on-a-constant-record-item: the same
      *> program with the violation removed (the clause says WITH NO
      *> SET).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C132.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5C132.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5C133.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N CONSTANT RECORD PIC 9 VALUE 1 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C5C133.
