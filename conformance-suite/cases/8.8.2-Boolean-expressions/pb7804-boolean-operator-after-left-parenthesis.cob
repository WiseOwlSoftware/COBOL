      *>--- conformance-case
      *> id: pb7804-boolean-operator-after-left-parenthesis
      *> rules: [SR-8.8.2-6, 2002-SR-8.8.2-5, 2014-SR-8.8.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO table of the combination of symbols in boolean expressions
      *> (2002 and 2014 8.8.2 Table 5, 2023 8.8.2 Table 4): a boolean
      *> operator may not follow a left parenthesis. The permitted
      *> pairs run in pb7804_boolean_pairs_permitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BT5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       01 N1 PIC 9(4) VALUE 1010.
       PROCEDURE DIVISION.
           COMPUTE BR = (B-AND B1)
           DISPLAY BR
           STOP RUN.
