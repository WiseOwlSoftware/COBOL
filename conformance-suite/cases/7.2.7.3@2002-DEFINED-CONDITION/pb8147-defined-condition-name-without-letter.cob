      *>--- conformance-case
      *> id: pb8147-defined-condition-name-without-letter
      *> rules: [2002-FMT-7.2.7.3.1, 2014-SR-8.3.1.1.1-p5]
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 (§2002:8.3.1.1.1; §2014:8.3.1.1.1): "With the
      *> exception of section-names, paragraph-names, and
      *> level-numbers, each user-defined word shall contain at least
      *> one basic letter or extended letter." A
      *> compilation-variable-name is a user-defined word. The defined
      *> condition may name a variable no DEFINE directive defines, so
      *> nothing but this rule refuses the word. Its control is
      *> pb8147_names_with_a_letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8147I.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1-2 IS NOT DEFINED
           DISPLAY "OK".
       >>END-IF
           STOP RUN.
