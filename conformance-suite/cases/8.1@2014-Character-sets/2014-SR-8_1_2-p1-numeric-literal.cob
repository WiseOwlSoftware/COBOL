      *>--- conformance-case
      *> id: 2014-SR-8_1_2-p1-numeric-literal
      *> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: numeric_literal_of_the_repertoire
      *> source-format: fixed
      *>---
      *> A numeric literal is written in the characters of the COBOL
      *> character repertoire (Table 2: 0 to 9). The fullwidth digits
      *> U+FF11 U+FF12 are not in it (§2023:8.1.3.1 p1,
      *> §2014:8.1.2 p1, §2002:8.1.2 p1). Nor are they a data-name: the
      *> program defines none of these characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       PROCEDURE DIVISION.
<<         ADD １２ TO N.
           DISPLAY "OK".
           STOP RUN.
