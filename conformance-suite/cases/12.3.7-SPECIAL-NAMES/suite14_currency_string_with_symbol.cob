      *>--- conformance-case
      *> id: suite14_currency_string_with_symbol
      *> rules: [SR-12.3.7.3-23, 2014-SR-12.3.6.2-23,
      *>    2002-SR-12.2.6.2-20, SR-12.3.7.3-26, 2014-SR-12.3.6.2-26,
      *>    2002-SR-12.2.6.2-22, SR-12.3.7.3-27, 2014-SR-12.3.6.2-27,
      *>    2002-SR-12.2.6.2-23]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR23: "literal-7 is the currency string and
      *> literal-8 is the associated currency symbol."
      *> The string "shall contain at least one nonspace character"
      *> (§2014:12.3.6.2 SR23a; §2002:12.2.6.2 SR20a): E U has two of
      *> them and a space. Fails if a compiler refuses each string that has a
      *> space.
      *> A three-character currency string with the symbol U. The
      *> control of the cases that refuse a string or a symbol from the
      *> 2002 standard on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WETFG57.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "E;U" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "E U" WITH PICTURE SYMBOL "T".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC U9.
       01 E3 PIC T99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E1
           DISPLAY E1 "/"
           MOVE 12 TO E3
           DISPLAY E3 "/"
           STOP RUN.
