      *>--- conformance-case
      *> id: dde-constant-record-typedef
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: dde-constant-record-typedef-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR13 (§2014:13.16.2 SR13): the TYPEDEF clause shall not be specified
      *> in the same entry as the CONSTANT RECORD clause.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  C TYPEDEF CONSTANT RECORD.
           05  X PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
