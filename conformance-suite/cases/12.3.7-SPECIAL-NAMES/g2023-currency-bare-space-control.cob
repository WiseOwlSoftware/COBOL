      *>--- conformance-case
      *> id: g2023-currency-bare-space-control
      *> rules: [SR-12.3.7.3-22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of g2023-currency-bare-space:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURBARSPBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "U".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
