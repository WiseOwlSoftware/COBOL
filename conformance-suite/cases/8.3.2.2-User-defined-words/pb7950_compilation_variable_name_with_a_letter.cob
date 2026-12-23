      *>--- conformance-case
      *> id: pb7950_compilation_variable_name_with_a_letter
      *> rules: [SR-8.3.2.2-p5, 2002-SR-8.3.1.1.1-p5,
      *>    2014-SR-8.3.1.1.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7950 - 8.3.2.2: "With the exception of
      *> section-names, paragraph-names, and level-numbers, each
      *> user-defined word shall contain at least one basic letter or
      *> extended letter". A compilation-variable-name is a
      *> user-defined word. COBOL-2002 and 2014: 8.3.1.1.1.
      *> The control: the name 1-A begins with a digit and holds a
      *> letter.
       >>DEFINE 1-A AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7950C.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1-A = 5
           DISPLAY "five".
       >>END-IF
           STOP RUN.
