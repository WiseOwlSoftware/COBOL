      *>--- conformance-case
      *> id: suite14-combining-character-first
      *> rules: [2014-GR-8.1.2.1-4]
      *> requires: [A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.1.2.1 GR4 b: "Characters identified as combining
      *> characters in Annex B shall not be written as the first or
      *> last character of a user-defined word." The data-name begins
      *> with the combining character U+093E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WB07F033.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ाA PIC X VALUE "k".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
           STOP RUN.
