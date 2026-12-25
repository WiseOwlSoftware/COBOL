      *>--- conformance-case
      *> id: l1c04-constant-record-linkage
      *> rules: [SR-13.18.15.3-1, 2014-SR-13.18.15.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: l1c04-constant-record-linkage-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.15.3 SR1: "The CONSTANT RECORD clause may be specified
      *> only in the local-storage or working-storage sections."
      *> (§2014:13.18.15.2 SR1 says the same.)
      *> This leg: a record of the linkage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X VALUE "A".
       LINKAGE SECTION.
<<     01 LK-CFG CONSTANT RECORD.
          05 LK-TAG PIC X(4) VALUE "COBL".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W-X.
           GOBACK.
