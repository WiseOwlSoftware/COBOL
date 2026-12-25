      *>--- conformance-case
      *> id: alphabet-national-locale-name-undefined-control
      *> rules: [SR-12.3.7.3-24, 2014-SR-12.3.6.2-24,
      *>    2002-SR-12.2.6.2-21]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of alphabet-national-locale-name-undefined:
      *> the ALPHABET clause names LX, which the LOCALE clause
      *> defines. The order of two different characters is the one
      *> of the locale; two equal values are equal in each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NA.
       SPECIAL-NAMES.
           ALPHABET NA FOR NATIONAL IS LOCALE LX
           LOCALE LX IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N(3) VALUE N"ABC".
       01  N2 PIC N(3) VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF N1 = N2 DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL".
           STOP RUN.
