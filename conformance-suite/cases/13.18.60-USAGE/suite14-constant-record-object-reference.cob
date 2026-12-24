      *>--- conformance-case
      *> id: suite14-constant-record-object-reference
      *> rules: [SR-13.18.60.3-4, 2014-SR-13.18.60.2-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_constant_record_usages
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR4: "shall not be specified in a data item
      *> described with the CONSTANT RECORD clause, or in any item
      *> subordinate to a data item described with the CONSTANT RECORD
      *> clause"
      *> An item subordinate to the constant record has the usage OBJECT
      *> REFERENCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W15JM8R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 K-A PIC X VALUE "A".
<<        05 K-P USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY K-A
           STOP RUN.
