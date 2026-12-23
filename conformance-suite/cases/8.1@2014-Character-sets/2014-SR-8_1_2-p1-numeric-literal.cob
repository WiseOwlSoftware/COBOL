      *>--- conformance-case
      *> id: 2014-SR-8_1_2-p1-numeric-literal
      *> rules: [2014-SR-8.1.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A numeric literal is written in the characters of the COBOL
      *> character repertoire (Table 2: 0 to 9). The fullwidth digits
      *> U+FF11 U+FF12 are not in it: COBOL2773.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       PROCEDURE DIVISION.
           ADD １２ TO N.
           DISPLAY "OK".
           STOP RUN.
