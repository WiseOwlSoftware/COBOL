      *>--- conformance-case
      *> id: c13n2-constant-record-subject-receiving
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13n2-constant-record-subject-receiving-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.15.3 SR2: "Neither the data item described by the
      *> subject of the entry nor any data item subordinate to the subject
      *> of the entry shall be specified as a receiving data item."
      *> (§2014:13.18.15.2 SR2 says the same.)
      *> The subject of the entry receives a MOVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2D77DBA8A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CG CONSTANT RECORD.
          05 CN PIC X(3) VALUE "old".
       01 W PIC X(3) VALUE "new".
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE W TO CG
           DISPLAY "DONE"
           STOP RUN.
