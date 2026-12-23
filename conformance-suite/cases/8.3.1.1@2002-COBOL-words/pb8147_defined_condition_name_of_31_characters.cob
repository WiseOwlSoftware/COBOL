      *>--- conformance-case
      *> id: pb8147_defined_condition_name_of_31_characters
      *> rules: [2002-SR-8.3.1.1-p1, 2014-SR-8.3.1.1-p1, SR-8.3.2.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> A COBOL word is "a character-string of not more than 31
      *> characters" (§2002:8.3.1.1, §2014:8.3.1.1). The
      *> compilation-variable-name of a defined condition is one,
      *> whether or not a DEFINE directive defines the variable.
      *> This name has 31. At 2023 the limit is 63 (§2023:8.3.2.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8147K.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF ABCDEFGHIJKLMNOPQRSTUVWXYZ01234 IS DEFINED
           DISPLAY "DEFINED".
       >>ELSE
           DISPLAY "NOT DEFINED".
       >>END-IF
           STOP RUN.
