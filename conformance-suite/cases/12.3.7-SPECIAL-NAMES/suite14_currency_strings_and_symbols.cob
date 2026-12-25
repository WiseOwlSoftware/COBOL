      *>--- conformance-case
      *> id: suite14_currency_strings_and_symbols
      *> rules: [SR-12.3.7.3-19, 2014-SR-12.3.6.2-19, SR-12.3.7.3-21,
      *>    2014-SR-12.3.6.2-21, SR-12.3.7.3-23, 2014-SR-12.3.6.2-23,
      *>    SR-12.3.7.3-26, 2014-SR-12.3.6.2-26, SR-12.3.7.3-27,
      *>    2014-SR-12.3.6.2-27, 2014-SR-12.3.6.2-18, SR-12.3.7.3-18, SR-12.3.7.3-28,
      *>    2014-SR-12.3.6.2-28]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR21: "No two CURRENCY SIGN clauses within a
      *> single source unit shall specify equivalent currency symbols
      *> unless they specify identical currency strings."
      *> §2014:12.3.6.2 SR23b: "except for the digits 0 through 9 and
      *> the characters"
      *> Two clauses give the equivalent symbols U and u the identical
      *> string EU. A third gives a string with a space and characters
      *> that are excluded from a symbol but not from a string; its
      *> floating insertion string of two symbols puts one space before
      *> the string when the suppressed position is zero. The fourth is
      *> a national string with the PICTURE SYMBOL phrase it needs. The
      *> control of the cases that refuse a string or a symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11KS7HV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "u"
           CURRENCY SIGN IS " /;(=)" WITH PICTURE SYMBOL "T"
           CURRENCY SIGN IS N"$" WITH PICTURE SYMBOL "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC U9.
       01 E2 PIC u9.
       01 E3 PIC TT9.
       01 E4 PIC F9 USAGE NATIONAL.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E1 E2 E3 E4
           DISPLAY E1 "/" E2 "/" E3 "/"
           COMPUTE N = FUNCTION LENGTH(E4)
           DISPLAY N
           STOP RUN.
