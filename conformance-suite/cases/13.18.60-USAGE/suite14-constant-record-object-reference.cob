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
      *> The level 1 entry with the CONSTANT RECORD clause has the usage
      *> OBJECT REFERENCE itself, which SR14 allows at level 1, so only
      *> SR4 is broken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W15JM8R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 K CONSTANT RECORD USAGE OBJECT REFERENCE.
       01 A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
           STOP RUN.
