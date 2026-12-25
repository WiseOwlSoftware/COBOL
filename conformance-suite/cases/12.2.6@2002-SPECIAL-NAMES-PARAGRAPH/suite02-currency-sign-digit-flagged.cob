      *>--- conformance-case
      *> id: suite02-currency-sign-digit-flagged
      *> rules: [2002-SR-12.2.6.2-19, 2014-SR-12.3.6.2-22]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite02-currency-sign-e-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR19: "If the PICTURE SYMBOL phrase is not
      *> specified, literal-7 shall consist of a single character that
      *> is not one of the following", and a digit 0 through 9 is in the
      *> list. The marked line writes 5. suite02-currency-sign-e-control
      *> has another character in its place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2CCE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<       CURRENCY SIGN IS "5".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
