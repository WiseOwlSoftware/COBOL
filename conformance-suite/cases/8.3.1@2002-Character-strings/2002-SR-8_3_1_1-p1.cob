      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-p1
      *> rules: [2002-SR-8.3.1.1-p1, 2014-SR-8.3.1.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2002-SR-8_3_1_1-p1-legal
      *>---
      *> §2002:8.3.1.1 and §2014:8.3.1.1: "A COBOL word is a
      *> character-string of not more than 31 characters". The marked
      *> entry has a data-name of 32: three groups of ten letters and
      *> two hyphens. The control has one of 31.
      *> Fails if only names of digits are measured. From 2023 a word
      *> has up to 63 characters (§2023:8.3.2.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WORDLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ABCDEFGHIJ-ABCDEFGHIJ-ABCDEFGHIJ PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
