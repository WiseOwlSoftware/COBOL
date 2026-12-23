      *>--- conformance-case
      *> id: pb8147-defined-condition-name-of-32-characters
      *> rules: [2002-SR-8.3.1.1-p1, 2014-SR-8.3.1.1-p1]
      *> source-format: fixed
      *>---
      *> A COBOL word is "a character-string of not more than 31
      *> characters" (§2002:8.3.1.1, §2014:8.3.1.1). The
      *> compilation-variable-name of a defined condition is one,
      *> whether or not a DEFINE directive defines the variable.
      *> This name has 32. The control is
      *> pb8147_defined_condition_name_of_31_characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8147J.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF ABCDEFGHIJKLMNOPQRSTUVWXYZ012345 IS DEFINED
           DISPLAY "DEFINED".
       >>ELSE
           DISPLAY "NOT DEFINED".
       >>END-IF
           STOP RUN.
