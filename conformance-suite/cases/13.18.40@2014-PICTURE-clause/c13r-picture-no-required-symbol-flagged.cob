      *>--- conformance-case
      *> id: c13r-picture-no-required-symbol-flagged
      *> rules: [2002-SR-13.16.38.2-9, 2014-SR-13.18.40.2-8,
      *>    SR-13.18.40.3-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-strings-2002-legal
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR8 "Character-string-1 shall contain"
      *> at least one of A N X Z 1 9 * or two of + - or the currency
      *> symbol. B/0 has none of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPNSY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N31 PIC 9(31).
       01  E31 PIC Z(30)9.
<<     01  B1 PIC B/0.
       01  N1 PIC N(3) USAGE NATIONAL.
       01  N2 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
