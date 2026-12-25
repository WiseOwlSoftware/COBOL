      *>--- conformance-case
      *> id: dde-constant-record-synchronized
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: dde-constant-record-synchronized-ok
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR13 (§2014:13.16.2 SR13): SYNCHRONIZED shall not be specified
      *> under an entry with the CONSTANT RECORD clause.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD.
<<         05  X PIC 9(4) BINARY SYNCHRONIZED VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
