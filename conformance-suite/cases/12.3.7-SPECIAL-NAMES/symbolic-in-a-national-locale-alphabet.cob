      *>--- conformance-case
      *> id: symbolic-in-a-national-locale-alphabet
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: symbolic-in-a-national-locale-alphabet-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR16 g (§2014:12.3.6.2 SR16 g,
      *> §2002:12.2.6.2 SR16 g): "Alphabet-name-3 shall not
      *> reference an alphabet specified with the LOCALE phrase." NL
      *> is a national alphabet with that phrase.
      *> Fails if a compiler checks alphanumeric alphabets only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS LOCALE
<<         SYMBOLIC CHARACTERS FOR NATIONAL S1 IS 5 IN NL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
