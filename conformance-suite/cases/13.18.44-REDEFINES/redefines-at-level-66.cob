      *>--- conformance-case
      *> id: redefines-at-level-66
      *> rules: [SR-13.18.44.3-2, 2014-SR-13.18.44.2-2,
      *>    2002-SR-13.16.42.2-2, 1985-SR-VI.5.10.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: renames_without_redefines
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR2: "The level-numbers of data-name-2 and
      *> the subject of the entry shall be identical, but shall not be
      *> 66 or 88."
      *> Both entries of the REDEFINES clause have the level-number 66.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N004.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 A PIC X.
           05 B PIC X.
           66 R1 RENAMES A.
<<         66 R2 REDEFINES R1 RENAMES B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
