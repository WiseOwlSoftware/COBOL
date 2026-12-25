      *>--- conformance-case
      *> id: class-condition-national-locale-alphabet-control
      *> rules: [2002-SR-8.8.4.1.3.2-6, 2014-SR-8.8.4.1.3.2-2,
      *>    SR-8.8.4.4.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of class-condition-national-locale-alphabet: the
      *> same program with the alphabet of UCS-4, whose coded
      *> character set has the letters a, b and c.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLOC-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NLOC FOR NATIONAL IS LOCALE
           ALPHABET NUCS FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC N(3) VALUE N"abc".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N IS NUCS
               DISPLAY "IN THE SET"
           ELSE
               DISPLAY "NOT IN THE SET"
           END-IF
           STOP RUN.
