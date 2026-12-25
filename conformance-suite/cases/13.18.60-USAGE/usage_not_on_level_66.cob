      *>--- conformance-case
      *> id: usage_not_on_level_66
      *> rules: [SR-13.18.60.3-1, 2014-SR-13.18.60.2-1,
      *>    2002-SR-13.16.58.2-1, 2014-FMT-13.18.45.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR1: "The USAGE clause shall not be specified
      *> in a data description entry that has a level-number of 66 or
      *> 88."
      *> The control of pb488-usage-clause-on-level-66: the same
      *> program with the violation removed (the level-66 entry writes
      *> no USAGE clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
           05 A PIC X(2) VALUE "AB".
           05 B PIC X(2) VALUE "CD".
       66 R1 RENAMES A THRU B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY R1
           STOP RUN.
