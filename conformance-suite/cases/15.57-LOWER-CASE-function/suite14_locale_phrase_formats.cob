      *>--- conformance-case
      *> id: suite14_locale_phrase_formats
      *> rules: [2014-FMT-15.50.1, FMT-15.54.2, 2014-FMT-15.53.1,
      *>    FMT-15.57.2, 2014-FMT-15.90.1, FMT-15.97.2]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:15.3 AR7: "A locale-name defined in the SPECIAL-NAMES
      *> paragraph shall be specified."
      *> Each function is written with its optional locale and the two
      *> case functions without it as well. What a locale does to the
      *> result is the implementor's, so only the forms without one are
      *> displayed. The control of the refusals of these formats:
      *> suite14-locale-time-*, suite14-lower-case-* and
      *> suite14-upper-case-*.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6EMY1N.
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
           MOVE FUNCTION UPPER-CASE(X LOCALE LOC-1) TO T
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(1 LOC-1) TO T
           MOVE FUNCTION LOWER-CASE(X) TO T
           DISPLAY T(1:4)
           MOVE FUNCTION UPPER-CASE(X) TO T
           DISPLAY T(1:4)
           STOP RUN.
