      *>--- conformance-case
      *> id: g2002-classification-names-no-locale
      *> rules: [SR-12.3.6.3-3, 2014-SR-12.3.5.2-3, 2002-SR-12.2.5.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-classification-names-no-locale-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.3 SR3 - "Locale-name-1 and locale-name-2 shall be
      *> locale names defined in the SPECIAL-NAMES paragraph": NOLOC,
      *> the locale-name-1 of the ALPHANUMERIC phrase, is defined
      *> nowhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19LOC2B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         CHARACTER CLASSIFICATION FOR ALPHANUMERIC IS NOLOC.
       SPECIAL-NAMES.
           LOCALE TR IS SUITE-LOCALE.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
