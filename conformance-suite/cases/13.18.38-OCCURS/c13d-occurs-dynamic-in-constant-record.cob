      *>--- conformance-case
      *> id: c13d-occurs-dynamic-in-constant-record
      *> rules: [SR-13.18.38.3-33, 2014-SR-13.18.38.2-33]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-dynamic-in-constant-record-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR33: the dynamic-capacity format of OCCURS
      *> shall not be specified in or under an entry with the CONSTANT
      *> RECORD clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D426.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD.
<<         05 T PIC X OCCURS DYNAMIC VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
