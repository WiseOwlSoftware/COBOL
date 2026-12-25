      *>--- conformance-case
      *> id: redefines-of-condition-name-at-level-88
      *> rules: [SR-13.18.44.3-2, 2014-SR-13.18.44.2-2,
      *>    2002-SR-13.16.42.2-2, 1985-SR-VI.5.10.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: condition_names_without_redefines
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR2: "The level-numbers of data-name-2 and
      *> the subject of the entry shall be identical, but shall not be
      *> 66 or 88."
      *> The REDEFINES clause is written in an entry of level-number
      *> 88, naming an entry of level-number 88.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R003.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X.
           88  K1 VALUE "A".
<<         88  K2 REDEFINES K1 VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
