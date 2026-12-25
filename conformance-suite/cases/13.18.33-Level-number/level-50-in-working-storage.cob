      *>--- conformance-case
      *> id: level-50-in-working-storage
      *> rules: [2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5,
      *>    SR-13.18.33.3-5, 1985-SR-VI.5.7.3-3, 2002-SR-13.14.2-1,
      *>    2014-SR-13.16.2-1, SR-13.16.3-1,
      *>    2014-GR-13.18.33-p1, GR-13.18.33.1-p1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the level-number stands in the source, and the syntax
      *>    rules allow 1 through 49 for the hierarchy of the entries"}
      *> control: level-50-in-working-storage-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.33.3 SR5: entries in the working-storage section have level
      *> numbers 66, 77, 88, or 1 through 49.
      *> Fails if the marked line is accepted in silence.
      *> §2023:13.18.33.1: "Level numbers 1 through 49 indicate the
      *> position of a data item or screen item within the hierarchical
      *> structure"; 66, 77 and 88 are the numbers of special entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV50WO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<     50  X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
