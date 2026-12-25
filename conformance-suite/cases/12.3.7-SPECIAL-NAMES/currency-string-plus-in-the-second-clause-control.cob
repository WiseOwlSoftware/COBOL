      *>--- conformance-case
      *> id: currency-string-plus-in-the-second-clause-control
      *> rules: [SR-12.3.7.3-23, 2014-SR-12.3.6.2-23,
      *>    2002-SR-12.2.6.2-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of currency-string-plus-in-the-second-clause: the
      *> second currency string has a semicolon in place of the plus
      *> sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURLATEC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "E;" WITH PICTURE SYMBOL "T".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC U9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E
           DISPLAY E
           STOP RUN.
