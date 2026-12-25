      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-9
      *> rules: [2002-SR-13.16.38.2-9, 2014-SR-13.18.40.2-8,
      *>    2002-SR-13.16.38.2-6, SR-13.18.40.3-12,
      *>    2002-GR-13.16.38.3-12]
      *> flag: {kind: syntax, at: {from: 2002}, why: "SR9 states the
      *>     same requirement as a syntax rule"}
      *> control: 2002-SR-13_16_38_2-9-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR9 (§2014:13.18.40.2 SR8): character-string-1
      *> shall contain at least one of the symbols A, N, X, Z, 1, 9 and
      *> *, or at least two occurrences of one of the symbols +, - and
      *> the currency symbol. §2023:13.18.40.3 SR12 says so for an item
      *> without the FOR phrase.
      *> The character-string is one +, so there is no digit position
      *> either, where §2002:13.16.38.2 SR6 wants 1 through 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICONEPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC +.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
