      *>--- conformance-case
      *> id: currency-sign-alone-national-in-a-display-item
      *> rules: [SR-12.3.7.3-28, 2014-SR-12.3.6.2-28,
      *>    2002-SR-12.2.6.2-24]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: currency-sign-alone-national-in-a-display-item-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR28 (§2014:12.3.6.2 SR28, §2002:12.2.6.2
      *> SR24): "If literal-7 is of class national, the associated
      *> currency symbol may be used only to define a
      *> numeric-edited item with usage national." Literal-7 is
      *> N"W" without the PICTURE SYMBOL phrase, so it is the
      *> symbol itself; E has usage display. Fails if the class of
      *> literal-7 is kept only for a symbol that the phrase gives.
      *> In the control E has usage national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A09.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS N"W".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E PIC W9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
