      *>--- conformance-case
      *> id: alphabet-national-locale-name-undefined
      *> rules: [SR-12.3.7.3-24, 2014-SR-12.3.6.2-24,
      *>    2002-SR-12.2.6.2-21]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphabet-national-locale-name-undefined-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR24 (§2014:12.3.6.2 SR24, §2002:12.2.6.2
      *> SR21): "Locale-name-2 shall be a locale-name defined by
      *> the LOCALE clause." LY is defined by none; the LOCALE
      *> clause defines LX. Fails if the name is looked up only for
      *> an alphanumeric alphabet. The control names LX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET NA FOR NATIONAL IS LOCALE LY
           LOCALE LX IS SUITE-LOCALE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
