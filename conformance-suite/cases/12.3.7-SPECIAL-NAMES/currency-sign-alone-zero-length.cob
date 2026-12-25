      *>--- conformance-case
      *> id: currency-sign-alone-zero-length
      *> rules: [SR-12.3.7.3-22, 2014-SR-12.3.6.2-22]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: currency-sign-alone-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR22 (§2014:12.3.6.2 SR22): without the
      *> PICTURE SYMBOL phrase literal-7 "shall consist of a single
      *> character". Here it has none. Fails if only a literal of
      *> two characters or more is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
