      *>--- conformance-case
      *> id: dde-constant-record-external-weak
      *> rules: [SR-13.16.3-13]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: dde-constant-record-external-weak-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR13: if the CONSTANT RECORD clause is specified with
      *> the EXTERNAL clause, there shall also be a TYPE clause that
      *> specifies a strongly typed definition. Fails if accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  C CONSTANT RECORD EXTERNAL PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
