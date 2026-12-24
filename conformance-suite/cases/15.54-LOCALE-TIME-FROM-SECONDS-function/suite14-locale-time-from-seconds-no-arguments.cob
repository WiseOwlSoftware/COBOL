      *>--- conformance-case
      *> id: suite14-locale-time-from-seconds-no-arguments
      *> rules: [2014-FMT-15.50.1, FMT-15.54.2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_locale_phrase_formats
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:15.3 p1: "The definition of a function specifies the
      *> number of arguments required, which may be zero, one, or more."
      *> LOCALE-TIME-FROM-SECONDS is written without an argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WZI3Z2N.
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
<<         MOVE FUNCTION LOCALE-TIME-FROM-SECONDS TO T
           MOVE FUNCTION LOWER-CASE(X) TO T
           DISPLAY T(1:4)
           MOVE FUNCTION UPPER-CASE(X) TO T
           DISPLAY T(1:4)
           STOP RUN.
