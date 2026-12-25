      *>--- conformance-case
      *> id: currency-string-plus-in-the-second-clause
      *> rules: [SR-12.3.7.3-23, 2014-SR-12.3.6.2-23,
      *>    2002-SR-12.2.6.2-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: currency-string-plus-in-the-second-clause-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR23 b (§2023:12.3.7.3 SR23 b, §2002:12.2.6.2
      *> SR20 b): the currency string has no digit and none of the
      *> characters + - , . and *. The CURRENCY SIGN clause may be
      *> written more than once. The first clause complies, the
      *> currency string of the second contains the character +.
      *> Fails if the first CURRENCY SIGN clause alone is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURLATER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
<<         CURRENCY SIGN IS "E+" WITH PICTURE SYMBOL "T".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC U9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E
           DISPLAY E
           STOP RUN.
