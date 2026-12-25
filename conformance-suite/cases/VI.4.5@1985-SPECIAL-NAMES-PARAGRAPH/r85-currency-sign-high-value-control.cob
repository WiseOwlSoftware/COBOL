      *>--- conformance-case
      *> id: r85-currency-sign-high-value-control
      *> rules: [1985-SR-VI.4.5.3-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR12: "Literal-6 must not be a figurative
      *> constant." The control of r85-currency-sign-high-value: a
      *> nonnumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610U1C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "U".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
