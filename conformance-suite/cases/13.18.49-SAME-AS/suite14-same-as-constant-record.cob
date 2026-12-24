      *>--- conformance-case
      *> id: suite14-same-as-constant-record
      *> rules: [SR-13.18.49.3-10, 2014-SR-13.18.49.2-10]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_same_as_record
      *> source-format: fixed
      *>---
      *> §2014:13.18.49.2 SR10: "The description of data-name-1 shall
      *> not contain a CONSTANT RECORD clause."
      *> The entry that SAME AS names has the CONSTANT RECORD clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKU0QTZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T CONSTANT RECORD.
          05 T-A PIC X(2) VALUE "AB".
<<     01 S SAME AS T.
       PROCEDURE DIVISION.
       MAIN-P.
               DISPLAY T-A OF T
           STOP RUN.
