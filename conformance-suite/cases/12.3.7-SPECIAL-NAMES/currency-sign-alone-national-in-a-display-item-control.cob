      *>--- conformance-case
      *> id: currency-sign-alone-national-in-a-display-item-control
      *> rules: [SR-12.3.7.3-28, 2014-SR-12.3.6.2-28,
      *>    2002-SR-12.2.6.2-24]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> currency-sign-alone-national-in-a-display-item: E has
      *> usage national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A10.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS N"W".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC W9.99 USAGE NATIONAL.
       01  X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO E
           MOVE E TO X
           DISPLAY X
           STOP RUN.
