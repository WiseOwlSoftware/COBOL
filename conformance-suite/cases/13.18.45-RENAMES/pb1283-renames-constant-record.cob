*>--- conformance-case
*> id: pb1283-renames-constant-record
*> rules: [SR-13.18.45.3-6, 2014-SR-13.18.45.2-6]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb1283-renames-constant-record-ok
*> source-format: free
*>---
      *> §2023:13.18.45.3 SR6: "Neither data-name-2 nor data-name-3 shall
      *> refer to an entry within a record whose data description entry
      *> includes the CONSTANT RECORD clause." (§2014:13.18.45.2 SR6 says
      *> the same.)
      *> A and B are within a CONSTANT RECORD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R CONSTANT RECORD.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       66 X1 RENAMES A THRU B. *> <<
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
