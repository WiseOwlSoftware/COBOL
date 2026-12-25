      *>--- conformance-case
      *> id: 2002-SR-13_14_2-1
      *> rules: [2002-SR-13.14.2-1, 2014-SR-13.16.2-1,
      *>    2014-SR-13.18.33.2-5, SR-13.18.33.3-5, SR-8.5.1.3.2-p1,
      *>    2014-SR-8.5.1.2.1-p1, 2002-SR-8.5.1.2.1-p1,
      *>    1985-SR-IV.4.3.2.1-p1, 1985-SR-VI.5.3.3-1,
      *>    1985-SR-VI.5.7.3-3, SR-13.16.3-1]
      *> flag: {kind: syntax, at: {from: 85}, why: "The level-number
      *>    is in the source text"}
      *> control: level_number_49_of_an_elementary_item
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.3.2 p1 (§2014:8.5.1.2.1, §2002:8.5.1.2.1,
      *> §1985:IV.4.3.2.1): less inclusive data items are assigned
      *> "level-numbers not greater in value than 49. There are special
      *> level-numbers, 66, 77, and 88". §2002:13.14.2 SR1 and
      *> §2014:13.16.2 SR1: "Level-number may be 77 or 1 through 49."
      *> The marked entry has level-number 50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  PART-1.
<<           50  LEAF PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY LEAF
           STOP RUN.
