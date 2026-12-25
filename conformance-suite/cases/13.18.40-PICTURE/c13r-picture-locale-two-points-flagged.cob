      *>--- conformance-case
      *> id: c13r-picture-locale-two-points-flagged
      *> rules: [2002-SR-13.16.38.2-29, 2014-SR-13.18.40.2-31,
      *>    SR-13.18.40.3-34, 2002-SR-13.16.38.5-T12.3,
      *>    2014-SR-13.18.40.5-T12.3, SR-13.18.40.6-T11.3,
      *>    2014-SR-13.18.40.5-p9, 2002-SR-13.16.38.5-p9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-locale-legal
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR34 "Each of the symbols from the set '+',
      *> '.', the currency symbol may appear only once in
      *> character-string-1."
      *> The symbol '.' appears twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLPNT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A1 PIC 9.9.9 LOCALE IS L SIZE IS 8.
       01  A2 PIC +9 LOCALE IS L SIZE IS 8.
       01  A3 PIC $9 LOCALE IS L SIZE IS 8.
       01  B1 PIC +9.99 LOCALE IS L SIZE IS 12.
       01  B2 PIC $9.9 LOCALE IS L SIZE IS 12.
       01  C1 PIC 9(31) LOCALE IS L SIZE IS 60.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
