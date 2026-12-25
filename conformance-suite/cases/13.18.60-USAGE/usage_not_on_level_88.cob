      *>--- conformance-case
      *> id: usage_not_on_level_88
      *> rules: [SR-13.18.60.3-1, 2014-SR-13.18.60.2-1,
      *>    2002-SR-13.16.58.2-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR1: "The USAGE clause shall not be specified
      *> in a data description entry that has a level-number of 66 or
      *> 88."
      *> The control of pb488-usage-clause-on-level-88: the same
      *> program with the violation removed (the level-88 entry writes
      *> no USAGE clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
           88 C VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF C DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
