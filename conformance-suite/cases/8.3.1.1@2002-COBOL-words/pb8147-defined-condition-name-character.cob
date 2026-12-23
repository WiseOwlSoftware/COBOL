      *>--- conformance-case
      *> id: pb8147-defined-condition-name-character
      *> rules: [2002-SR-8.3.1.1-p1, 2014-SR-8.3.1.1-p1, SR-8.3.2.1-p1]
      *> source-format: fixed
      *>---
      *> Each character of a COBOL word is one of the basic letters,
      *> basic digits, extended letters, hyphen and underscore
      *> (§2023:8.3.2.1; §2014:8.3.1.1; §2002:8.3.1.1). The euro
      *> sign is none of them, and the name of a defined condition is
      *> a COBOL word. The control is pb8147_names_with_a_letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8147M.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF A€B IS DEFINED
           DISPLAY "DEFINED".
       >>ELSE
           DISPLAY "NOT DEFINED".
       >>END-IF
           STOP RUN.
