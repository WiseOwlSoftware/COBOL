      *>--- conformance-case
      *> id: symbolic-in-a-national-locale-alphabet-control
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of symbolic-in-a-national-locale-alphabet: the
      *> clause does not name the alphabet.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS LOCALE
           SYMBOLIC CHARACTERS FOR NATIONAL S1 IS 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
