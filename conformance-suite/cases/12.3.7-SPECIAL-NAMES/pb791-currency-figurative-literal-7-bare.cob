      *>--- conformance-case
      *> id: pb791-currency-figurative-literal-7-bare
      *> rules: [SR-12.3.7.3-18, 2014-SR-12.3.6.2-18,
      *>    2002-SR-12.2.6.2-18, 1985-SR-VI.4.5.3-12]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb791-currency-figurative-literal-7-bare-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR18 - "Literal-7 shall be an alphanumeric or
      *> national literal that is not a figurative constant": ALL "U" is
      *> a figurative constant, and the character it stands for is one
      *> that a currency symbol may be, so nothing but the figurative
      *> constant is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS ALL "U".
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
