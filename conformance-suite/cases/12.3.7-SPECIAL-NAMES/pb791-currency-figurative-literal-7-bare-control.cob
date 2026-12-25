      *>--- conformance-case
      *> id: pb791-currency-figurative-literal-7-bare-control
      *> rules: [SR-12.3.7.3-18, 2014-SR-12.3.6.2-18,
      *>    2002-SR-12.2.6.2-18, 1985-SR-VI.4.5.3-12]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb791-currency-figurative-literal-7-bare:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791AK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "U".
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
