      *>--- conformance-case
      *> id: picture-two-different-currency-symbols
      *> rules: [2002-SR-13.16.38.2-20, 2014-SR-13.18.40.2-21]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: picture-two-different-currency-symbols-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR21 (§2002:13.16.38.2 SR20): "For fixed
      *> insertion, only one currency symbol and only one editing sign
      *> control symbol may be used in character-string-1."
      *> $ and U are two currency symbols, each written once, at the
      *> two ends where a currency symbol may stand. Fails if a
      *> compiler counts each symbol for itself and refuses only one
      *> that occurs again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310CS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC $99U.
       01  B PIC U99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO A B.
           DISPLAY "[" A "]".
           DISPLAY "[" B "]".
           STOP RUN.
