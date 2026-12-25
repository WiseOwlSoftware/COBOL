      *>--- conformance-case
      *> id: r85-currency-sign-high-value
      *> rules: [1985-SR-VI.4.5.3-12]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-currency-sign-high-value-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR12: "Literal-6 must not be a figurative
      *> constant." HIGH-VALUE is one, written by its name;
      *> pb791-currency-figurative-literal-7-bare has the form ALL
      *> literal. A compiler that takes a named figurative constant as
      *> its one character accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610U1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS HIGH-VALUE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
