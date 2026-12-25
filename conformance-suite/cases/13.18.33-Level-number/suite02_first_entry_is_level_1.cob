      *>--- conformance-case
      *> id: suite02_first_entry_is_level_1
      *> rules: [GR-13.18.33.4-1, 2014-GR-13.18.33.3-1,
      *>    GR-13.11.1-p1, 2014-GR-13.11-p1, 2002-GR-13.10-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.11.1 (§2014:13.11, §2002:13.10): the first data
      *> description entry of a record has level-number 1, and an
      *> item of level-number 1 is a record. Each of the two
      *> records holds its own characters. The control of
      *> pb1246-section-first-entry-not-level-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02FEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  A PIC X VALUE "A".
           05  B PIC X VALUE "B".
       01  R2 PIC X(3) VALUE "CDE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" R1 "][" R2 "]"
           STOP RUN.
