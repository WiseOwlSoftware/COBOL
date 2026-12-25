      *>--- conformance-case
      *> id: picture-locale-32-digits-with-suppression
      *> rules: [SR-13.18.40.3-35, 2014-SR-13.18.40.2-32,
      *>    2002-SR-13.16.38.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-locale-legal
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR35 (§2014:13.18.40.2 SR32): "The number of
      *> digit positions described by character-string-1 shall range
      *> from 1 through 31." 31 symbols Z and one symbol 9 are 32 digit
      *> positions. Fails if only the symbols 9 are counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICL32Z.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC 9.99 LOCALE IS L SIZE IS 8.
<<     01  C1 PIC Z(31)9 LOCALE IS L SIZE IS 60.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
