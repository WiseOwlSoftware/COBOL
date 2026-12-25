      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-1
      *> rules: [2014-SR-13.18.51.2-1, 2002-SR-13.16.49.2-1,
      *>    SR-13.18.51.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_51_2-1-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2014:13.18.51.2 SR1 (§2002:13.16.49.2 SR1, §2023:13.18.51.3
      *> SR1): "A SELECT WHEN clause may be specified only at the 01
      *> level of a record description entry". It is in an entry of
      *> level 77. A compiler that refuses the clause only in
      *> subordinate entries accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51L77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     77  X PIC X SELECT WHEN OTHER.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
