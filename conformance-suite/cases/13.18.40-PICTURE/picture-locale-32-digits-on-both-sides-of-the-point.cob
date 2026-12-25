      *>--- conformance-case
      *> id: picture-locale-32-digits-on-both-sides-of-the-point
      *> rules: [SR-13.18.40.3-35, 2014-SR-13.18.40.2-32,
      *>     2002-SR-13.16.38.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-locale-legal
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR35: "The number of digit positions
      *> described by character-string-1 shall range from 1 through
      *> 31." 16 digit positions before the decimal point and 16 after
      *> it are 32. Fails if the digit positions of one side alone are
      *> counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICL32B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC 9.99 LOCALE IS L SIZE IS 8.
<<     01  C1 PIC 9(16).9(16) LOCALE IS L SIZE IS 60.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
