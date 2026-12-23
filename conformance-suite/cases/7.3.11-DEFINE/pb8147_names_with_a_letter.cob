      *>--- conformance-case
      *> id: pb8147_names_with_a_letter
      *> rules: [SR-7.3.11.3-1, 2002-SR-7.2.9.2-1, 2014-SR-7.3.9.2-1,
      *>    2014-SR-8.3.1.1.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 (§2002:8.3.1.1.1; §2014:8.3.1.1.1): "With the
      *> exception of section-names, paragraph-names, and
      *> level-numbers, each user-defined word shall contain at least
      *> one basic letter or extended letter." A
      *> compilation-variable-name is a user-defined word. The control
      *> of the pb8147 refusals. One letter is enough, at the end or in
      *> the middle. A number and an arithmetic expression in a
      *> directive are no words: 12 and 1 - 2 are asked nothing. It
      *> displays DEF, NOT, SUM and NUM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8147C.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>DEFINE 1-2A AS 1
       >>IF 1-2A IS DEFINED
           DISPLAY "DEF".
       >>END-IF
       >>IF 1-B-2 IS NOT DEFINED
           DISPLAY "NOT".
       >>END-IF
       >>IF 1 - 2 < 1-2A
           DISPLAY "SUM".
       >>END-IF
       >>IF 12 > 1-2A
           DISPLAY "NUM".
       >>END-IF
           STOP RUN.
