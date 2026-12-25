      *>--- conformance-case
      *> id: pb544-usage-message-tag-in-constant-record
      *> rules: [SR-13.18.60.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite14_constant_record_usages
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR4: the MESSAGE-TAG phrase "shall not be
      *> specified in a data item described with the CONSTANT RECORD
      *> clause, or in any item subordinate to a data item described
      *> with the CONSTANT RECORD clause".
      *> The level 1 entry with the CONSTANT RECORD clause has the usage
      *> MESSAGE-TAG itself, which SR14 allows at level 1, so only
      *> SR4 is broken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB544SR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  CFG CONSTANT RECORD USAGE MESSAGE-TAG.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY A
           STOP RUN.
