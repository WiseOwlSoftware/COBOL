      *>--- conformance-case
      *> id: class-in-a-national-locale-alphabet
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: class-in-a-national-locale-alphabet-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR17 d (§2014:12.3.6.2 SR17 d,
      *> §2002:12.2.6.2 SR17 d): "Alphabet-name-4 shall not
      *> reference an alphabet specified with the LOCALE phrase." NL
      *> is a national alphabet with that phrase.
      *> Fails if a compiler checks alphanumeric alphabets only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS LOCALE
<<         CLASS CZ FOR NATIONAL IS N"P" IN NL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
