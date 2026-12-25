      *>--- conformance-case
      *> id: redefines_same_level_numbers
      *> rules: [SR-13.18.44.3-2, 2014-SR-13.18.44.2-2,
      *>    2002-SR-13.16.42.2-2, SR-13.18.44.3-3,
      *>    2014-SR-13.18.44.2-3, 2002-SR-13.16.42.2-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR2: "The level-numbers of data-name-2 and
      *> the subject of the entry shall be identical, but shall not be
      *> 66 or 88."
      *> The control of pb1280-redefines-level-77-target: the same
      *> program with the violation removed (both entries are of level
      *> 1). SR3: the clause "shall not be specified in level 1 entries
      *> in the file section"; these are in working storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C036.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
