      *>--- conformance-case
      *> id: c13n2-constant-record-subordinate-receiving
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13n2-constant-record-subordinate-receiving-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.15.3 SR2: "Neither the data item described by the
      *> subject of the entry nor any data item subordinate to the subject
      *> of the entry shall be specified as a receiving data item."
      *> (§2014:13.18.15.2 SR2 says the same.)
      *> This leg: an item subordinate to the subject receives a MOVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2A0214C6B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CN PIC 9(4) VALUE 7.
       01 W PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE W TO CN
           DISPLAY "DONE"
           STOP RUN.
