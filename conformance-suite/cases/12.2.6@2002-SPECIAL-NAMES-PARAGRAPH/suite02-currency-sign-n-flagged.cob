      *>--- conformance-case
      *> id: suite02-currency-sign-n-flagged
      *> rules: [2002-SR-12.2.6.2-19, 2014-SR-12.3.6.2-22]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite02-currency-sign-n-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR11: "Literal-6 which appears in the CURRENCY
      *> SIGN clause is used in the PICTURE clause to represent the
      *> currency symbol. The literal must be nonnumeric and is limited
      *> to a single"
      *> §2002:12.2.6.2 SR19: "alphabetic characters A, B, C, D, E, N,
      *> P, R, S, V, X, Z, or their lowercase equivalents" are among the
      *> characters that literal-7 shall not consist of when no PICTURE
      *> SYMBOL phrase is specified.
      *> The line whose sequence number area reads << writes the letter
      *> N as the CURRENCY SIGN literal, the one violation at 2002; it
      *> is legal at 85, where the same program is the 85 test of that
      *> rule. Its control suite02-currency-sign-n-control is the
      *> program with another character as the currency sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2CSN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "N".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
