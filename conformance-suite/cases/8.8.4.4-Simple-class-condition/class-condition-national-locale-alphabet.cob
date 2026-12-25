      *>--- conformance-case
      *> id: class-condition-national-locale-alphabet
      *> rules: [2002-SR-8.8.4.1.3.2-6, 2014-SR-8.8.4.1.3.2-2,
      *>    SR-8.8.4.4.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: class-condition-national-locale-alphabet-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.3 SR2 (§2002:8.8.4.1.3.2 SR6, §2014:8.8.4.1.3.2
      *> SR2): "Alphabet-name-1 shall not reference an alphabet
      *> associated with a locale." The alphabet of the marked class
      *> condition is FOR NATIONAL and its LOCALE phrase associates it
      *> with a locale; the item tested is national. Fails if only the
      *> alphanumeric alphabets are held to the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLOC.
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
<<         IF N IS NLOC
               DISPLAY "IN THE SET"
           ELSE
               DISPLAY "NOT IN THE SET"
           END-IF
           STOP RUN.
