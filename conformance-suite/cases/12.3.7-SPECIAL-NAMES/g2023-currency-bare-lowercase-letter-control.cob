      *>--- conformance-case
      *> id: g2023-currency-bare-lowercase-letter-control
      *> rules: [SR-12.3.7.3-22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of g2023-currency-bare-lowercase-letter:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURBARLEBBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "g".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
