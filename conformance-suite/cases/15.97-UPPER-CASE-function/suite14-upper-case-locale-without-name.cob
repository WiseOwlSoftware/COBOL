      *>--- conformance-case
      *> id: suite14-upper-case-locale-without-name
      *> rules: [2014-FMT-15.90.1, FMT-15.97.2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_locale_phrase_formats
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:15.3 p1: "The definition of a function specifies the
      *> number of arguments required, which may be zero, one, or more."
      *> LOCALE is written without the locale-name the format prints
      *> after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W18PNLLQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "aBcD".
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOWER-CASE(X LOCALE LOC-1) TO T
<<         MOVE FUNCTION UPPER-CASE(X LOCALE) TO T
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(1 LOC-1) TO T
           MOVE FUNCTION LOWER-CASE(X) TO T
           DISPLAY T(1:4)
           MOVE FUNCTION UPPER-CASE(X) TO T
           DISPLAY T(1:4)
           STOP RUN.
