      *>--- conformance-case
      *> id: 2014-SR-13_16_2-6
      *> rules: [2014-SR-13.16.2-6, SR-13.16.3-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_16_2-6-ok
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR6 (§2023:13.16.3 SR6): "The CONSTANT RECORD and
      *> GLOBAL clauses may be specified only in data description
      *> entries whose level-number is 1." The CONSTANT RECORD clause is
      *> in an entry of level 77. A compiler that refuses the clause
      *> only in subordinate entries accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CR77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     77  C CONSTANT RECORD PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
