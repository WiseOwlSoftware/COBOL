      *>--- conformance-case
      *> id: dde-constant-record-select-when
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: dde-constant-record-select-when-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR13: a select-when clause shall not be specified in the
      *> same data description entry as the CONSTANT RECORD clause.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRSW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  C CONSTANT RECORD SELECT WHEN C-A.
           05  X PIC X VALUE "A".
               88  C-A VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
