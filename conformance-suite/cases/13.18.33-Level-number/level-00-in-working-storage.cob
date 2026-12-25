      *>--- conformance-case
      *> id: level-00-in-working-storage
      *> rules: [2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5,
      *>    SR-13.18.33.3-5, 2002-SR-13.14.2-1, 2014-SR-13.16.2-1,
      *>    SR-13.16.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: level-50-in-working-storage-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR1 (§2014:13.16.2 SR1 and §2002:13.14.2 SR1 the
      *> same): "Level-number may be 77 or 1 through 49." The
      *> level-number of the marked entry is 00. Fails if it is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ALV0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         00  X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
