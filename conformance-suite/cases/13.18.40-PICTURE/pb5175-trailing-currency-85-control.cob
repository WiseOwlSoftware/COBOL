      *>--- conformance-case
      *> id: pb5175-trailing-currency-85-control
      *> rules: [SR-13.18.40.3-26, 1985-GR-VI.5.9.5-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5175-trailing-currency-85: the currency symbol
      *> is the leftmost character position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5175TC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC $999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
