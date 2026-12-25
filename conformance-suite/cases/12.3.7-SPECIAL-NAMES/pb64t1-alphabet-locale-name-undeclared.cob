      *>--- conformance-case
      *> id: pb64t1-alphabet-locale-name-undeclared
      *> rules: [SR-12.3.7.3-24, GR-8.3.2.2.14-p1, 2014-SR-12.3.6.2-24,
      *>    2014-GR-8.3.1.1.1.14-p1, 2002-GR-8.3.1.1.1.14-p1,
      *>    2002-SR-12.2.6.2-21]
      *> flag: {kind: syntax, at: {from: 2002}, why: "SR24 is a syntax
      *>    rule; the paragraph on the locale-name says where one is
      *>    defined, and the use of a word defined nowhere breaks both"}
      *> control: alphabet_of_the_current_locale
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR24: "Locale-name-2 shall be a locale-name
      *> defined by the LOCALE clause." §2014:8.3.1.1.1.14: "A
      *> locale-name is defined in the SPECIAL-NAMES paragraph." SV is
      *> defined by no LOCALE clause, so it is no locale-name, whatever
      *> locales the implementation or its environment knows by that
      *> name. The program has no LOCALE clause, whose operand would be
      *> the implementor's (§2014:12.3.6.3 GR5).
      *> Not shown: a definition that translates, and the elements that
      *> the locale specifies, which rest on that operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1AUND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET SWE IS LOCALE SV.
       PROCEDURE DIVISION.
           DISPLAY "CONTROL"
           STOP RUN.
