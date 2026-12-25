      *>--- conformance-case
      *> id: class-national-in-a-national-locale-alphabet
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR17d (§2014:12.3.6.2 SR17d, §2002:12.2.6.2
      *> SR17d): "Alphabet-name-4 shall not reference an alphabet
      *> specified with the LOCALE phrase." NL is a national alphabet
      *> with the LOCALE phrase and CN a national class. Fails if
      *> LOCALE is looked for in the alphanumeric alphabets only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28CNL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS LOCALE
<<         CLASS CN FOR NATIONAL IS N"A" THRU N"C" IN NL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
