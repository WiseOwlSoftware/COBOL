      *>--- conformance-case
      *> id: l1c04-constant-record-file-section
      *> rules: [SR-13.18.15.3-1, 2014-SR-13.18.15.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: l1c04-constant-record-file-section-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.15.3 SR1: "The CONSTANT RECORD clause may be specified
      *> only in the local-storage or working-storage sections."
      *> (§2014:13.18.15.2 SR1 says the same.)
      *> This leg: a record of the file section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C04B.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
<<     01 F1-REC CONSTANT RECORD.
          05 F1-TAG PIC X(4) VALUE "COBL".
       WORKING-STORAGE SECTION.
       01 W-X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W-X.
           STOP RUN.
