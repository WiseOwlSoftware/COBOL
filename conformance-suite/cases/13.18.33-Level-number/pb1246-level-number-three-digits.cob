      *>--- conformance-case
      *> id: pb1246-level-number-three-digits
      *> rules: [FMT-13.18.33.2, 2014-FMT-13.18.33.1, SR-8.3.2.2.13-p1,
      *>    2014-SR-8.3.1.1.1.13-p1, 2002-SR-8.3.1.1.1.13-p1, 1985-SR-IV.7.4-p6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1246_level_number_two_digits
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2.13, §2014:8.3.1.1.1.13 and §2002:8.3.1.1.1.13:
      *> "A level-number, expressed as a one-digit or two-digit number,
      *> indicates the hierarchical position of a data item".
      *> §1985:IV.7.4: "Level-numbers in the range 01, 02, ... , 09 may
      *> be written either as a single digit or as a zero followed by a
      *> significant digit."
      *> The marked entry writes level 1 with three digits.
      *> Fails if 001 is taken by its value for level 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THREEDIGITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     001  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A.
           STOP RUN.
