      *>--- conformance-case
      *> id: 2014-SR-12_3_6_2-28-control
      *> rules: [2014-SR-12.3.6.2-28, 2002-SR-12.2.6.2-24,
      *>    SR-12.3.7.3-28]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_6_2-28:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC U9.99.
       PROCEDURE DIVISION.
           MOVE 1.5 TO E
           DISPLAY E
           STOP RUN.
