      *>--- conformance-case
      *> id: classification-second-name-no-locale
      *> rules: [SR-12.3.6.3-3, 2014-SR-12.3.5.2-3, 2002-SR-12.2.5.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: classification-second-name-no-locale-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.3 SR3 (§2014:12.3.5.2 SR3, §2002:12.2.5.2
      *> SR3): "Locale-name-1 and locale-name-2 shall be locale
      *> names defined in the SPECIAL-NAMES paragraph." Without the
      *> FOR phrases the second name is locale-name-2. LOCA is
      *> defined and NOLOC is not.
      *> Fails if a compiler looks up the first name only, or the
      *> second one only after FOR NATIONAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108LA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         CHARACTER CLASSIFICATION IS LOCA NOLOC.
       SPECIAL-NAMES.
           LOCALE LOCA IS SUITE-LOCALE
           LOCALE LOCB IS SUITE-LOCALE-2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
