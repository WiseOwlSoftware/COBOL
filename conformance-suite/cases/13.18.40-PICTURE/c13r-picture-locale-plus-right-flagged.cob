      *>--- conformance-case
      *> id: c13r-picture-locale-plus-right-flagged
      *> rules: [2002-SR-13.16.38.2-30, 2014-SR-13.18.40.2-33,
      *>    SR-13.18.40.3-36, 2002-SR-13.16.38.5-T12.4,
      *>    2014-SR-13.18.40.5-T12.4, SR-13.18.40.6-T11.4,
      *>    2014-SR-13.18.40.5-p9, 2002-SR-13.16.38.5-p9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-locale-legal
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR36 "The currency symbol and the symbol '+'
      *> may be specified only to the left of the decimal point
      *> position."
      *> The '+' is to the right of the decimal point position.
      *> In the precedence table of format 2 the point may not stand
      *> before the symbol '+'; the 9 may follow both, so that cell alone
      *> refuses the string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLPRT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC 9.99 LOCALE IS L SIZE IS 8.
       01  A2 PIC +9 LOCALE IS L SIZE IS 8.
       01  A3 PIC $9 LOCALE IS L SIZE IS 8.
<<     01  B1 PIC .+9 LOCALE IS L SIZE IS 12.
       01  B2 PIC $9.9 LOCALE IS L SIZE IS 12.
       01  C1 PIC 9(31) LOCALE IS L SIZE IS 60.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
