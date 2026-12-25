      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-21-2
      *> rules: [2002-SR-13.16.61.2-21, 2014-SR-13.18.63.2-24,
      *>    SR-13.18.63.3-29]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_16_61_2-21-2-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR29: "If the category of the subject of the
      *> entry is boolean, the THROUGH phrase shall not be specified."
      *> (§2002:13.16.61.2 SR21 and §2014:13.18.63.2 SR24 say the same.)
      *> BR is a condition-name of a boolean item and its VALUE has a
      *> THROUGH phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS "A" "B" "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BF PIC 1(3).
<<        88 BR VALUE B"001" THRU B"011".
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
