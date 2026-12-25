      *>--- conformance-case
      *> id: property-on-a-constant-record-item
      *> rules: [SR-13.18.42.3-5, 2014-SR-13.18.42.2-5]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: property_on_a_constant_record_item_with_no_set
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR5: "If the PROPERTY clause is specified in
      *> a data item described with the CONSTANT RECORD clause, or in
      *> any data item subordinate to a data item described with the
      *> CONSTANT RECORD clause, the SET phrase shall be specified."
      *> The item is itself described with the CONSTANT RECORD clause
      *> and its PROPERTY clause has no SET phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5M103.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5M103.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5P002.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N CONSTANT RECORD PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C5P002.
