      *>--- conformance-case
      *> id: pb1246_level_number_two_digits
      *> rules: [FMT-13.18.33.2, 2014-FMT-13.18.33.1, SR-8.3.2.2.13-p1,
      *>    2014-SR-8.3.1.1.1.13-p1, 2002-SR-8.3.1.1.1.13-p1, 1985-SR-IV.7.4-p6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb1246-level-number-three-digits: level 1 with
      *> two digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWODIGITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A.
           STOP RUN.
