      *>--- conformance-case
      *> id: c13r-picture-locale-32-digits-flagged
      *> rules: [2014-SR-13.18.40.2-32, SR-13.18.40.3-35,
      *>    2002-SR-13.16.38.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-locale-legal
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR35 "The number of digit positions described
      *> by character-string-1 shall range from 1 through 31."
      *> The locale-edited item has 32 digit positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLDIG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC 9.99 LOCALE IS L SIZE IS 8.
       01  A2 PIC +9 LOCALE IS L SIZE IS 8.
       01  A3 PIC $9 LOCALE IS L SIZE IS 8.
       01  B1 PIC +9.99 LOCALE IS L SIZE IS 12.
       01  B2 PIC $9.9 LOCALE IS L SIZE IS 12.
<<     01  C1 PIC 9(32) LOCALE IS L SIZE IS 60.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
