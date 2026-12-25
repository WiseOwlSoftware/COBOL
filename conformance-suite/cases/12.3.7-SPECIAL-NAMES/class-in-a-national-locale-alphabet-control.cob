      *>--- conformance-case
      *> id: class-in-a-national-locale-alphabet-control
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of class-in-a-national-locale-alphabet: the
      *> clause does not name the alphabet.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS LOCALE
           CLASS CZ FOR NATIONAL IS N"P".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
