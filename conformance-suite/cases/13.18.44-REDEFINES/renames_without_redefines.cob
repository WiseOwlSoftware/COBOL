      *>--- conformance-case
      *> id: renames_without_redefines
      *> rules: [SR-13.18.44.3-2, 2014-SR-13.18.44.2-2,
      *>    2002-SR-13.16.42.2-2, 1985-SR-VI.5.10.3-2, FMT-13.16.2,
      *>    2002-FMT-13.14.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR2: "The level-numbers of data-name-2 and
      *> the subject of the entry shall be identical, but shall not be
      *> 66 or 88."
      *> The control of redefines-at-level-66: the same program with
      *> the violation removed (the level-66 entry has no REDEFINES
      *> clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C193.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 A PIC X.
           05 B PIC X.
           66 R1 RENAMES A.
           66 R2 RENAMES B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
