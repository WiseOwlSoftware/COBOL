      *>--- conformance-case
      *> id: condition_names_without_redefines
      *> rules: [SR-13.18.44.3-2, 2014-SR-13.18.44.2-2,
      *>    2002-SR-13.16.42.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR2: "The level-numbers of data-name-2 and
      *> the subject of the entry shall be identical, but shall not be
      *> 66 or 88."
      *> The control of redefines-of-condition-name-at-level-88: the
      *> same program with the violation removed (the second
      *> condition-name has no REDEFINES clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C037.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X.
           88  K1 VALUE "A".
           88  K2 VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
