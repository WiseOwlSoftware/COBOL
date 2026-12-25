      *>--- conformance-case
      *> id: level-50-in-local-storage
      *> rules: [2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5,
      *>    SR-13.18.33.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: level-50-in-local-storage-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.33.3 SR5: entries in the local-storage section have level
      *> numbers 66, 77, 88, or 1 through 49.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV50LO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  G.
<<     50  X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
