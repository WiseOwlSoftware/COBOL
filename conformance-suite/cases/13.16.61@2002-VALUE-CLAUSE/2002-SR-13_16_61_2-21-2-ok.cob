      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-21-2-ok
      *> rules: [2002-SR-13.16.61.2-21, 2014-SR-13.18.63.2-24,
      *>    SR-13.18.63.3-29]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_61_2-21-2: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C24F380CC8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS "A" "B" "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BF PIC 1(3).
          88 BR VALUE B"001" B"011".
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
