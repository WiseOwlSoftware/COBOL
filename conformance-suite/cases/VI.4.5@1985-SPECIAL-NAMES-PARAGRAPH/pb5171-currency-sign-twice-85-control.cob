      *>--- conformance-case
      *> id: pb5171-currency-sign-twice-85-control
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5171-currency-sign-twice-85: one CURRENCY
      *> SIGN clause. 12 in PIC L99 is L12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5171C2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "L".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM PIC L99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO A-ITEM.
           DISPLAY A-ITEM.
           STOP RUN.
