      *>--- conformance-case
      *> id: g2023-currency-bare-lowercase-letter
      *> rules: [SR-12.3.7.3-22]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: g2023-currency-bare-lowercase-letter-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR22 - "alphabetic characters A, B, C, D, E, N,
      *> P, R, S, V, X, Z, or their lowercase equivalents": e is the
      *> lowercase equivalent of E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURBARLEBB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "e".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
