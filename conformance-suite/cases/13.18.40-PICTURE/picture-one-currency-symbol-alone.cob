      *>--- conformance-case
      *> id: picture-one-currency-symbol-alone
      *> rules: [2002-SR-13.16.38.2-9, 2014-SR-13.18.40.2-8,
      *>    SR-13.18.40.3-12, 2014-SR-13.18.40.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-one-currency-symbol-alone-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR9 (§2014:13.18.40.2 SR8): character-string-1
      *> shall contain at least one of the symbols A, N, X, Z, 1, 9 and
      *> *, or at least two occurrences of one of the symbols +, - and
      *> the currency symbol. §2023:13.18.40.3 SR12 says so for an item
      *> without the FOR phrase.
      *> The character-string is one currency symbol. It has no digit
      *> position, where §2014:13.18.40.2 SR11 asks for one to 31; each
      *> string of a numeric-edited item without one breaks SR8 too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICONECS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC $.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
