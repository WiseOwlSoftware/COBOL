      *>--- conformance-case
      *> id: pb8147-define-name-without-letter
      *> rules: [SR-7.3.11.3-1, 2002-SR-7.2.9.2-1, 2014-SR-7.3.9.2-1]
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 (§2002:8.3.1.1.1; §2014:8.3.1.1.1): "With the
      *> exception of section-names, paragraph-names, and
      *> level-numbers, each user-defined word shall contain at least
      *> one basic letter or extended letter." A
      *> compilation-variable-name is a user-defined word. 1-2 is a
      *> COBOL word with no letter. Its control is
      *> pb8147_names_with_a_letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8147D.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>DEFINE 1-2 AS 1
           DISPLAY "OK".
           STOP RUN.
