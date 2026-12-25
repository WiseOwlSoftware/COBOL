      *>--- conformance-case
      *> id: picture-locale-repetition-of-zero
      *> rules: [SR-13.18.40.3-6, 2014-SR-13.18.40.2-6,
      *>    2002-SR-13.16.38.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-locale-repetition-of-one
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR7: "An unsigned non-zero integer that is
      *> enclosed in parentheses indicates the number of consecutive
      *> occurrences of the symbol". The rule is one of both formats;
      *> here the item has the LOCALE phrase and the integer is zero.
      *> A compiler that checks the character-string of the first
      *> format only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLZ0.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A1 PIC Z(0)9 LOCALE IS L SIZE IS 6.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
