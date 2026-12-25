      *>--- conformance-case
      *> id: numeric-value-of-symbolic-character-control
      *> rules: [SR-8.3.3.6.3-1, 2014-SR-8.3.1.2.5.2-1,
      *>    2002-SR-8.3.1.2.5.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of numeric-value-of-symbolic-character: the VALUE
      *> is ZERO, and the symbolic-character is moved to an
      *> alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5VALS-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET DIGITS-ONLY IS "7"
           SYMBOLIC CHARACTERS SEVEN IS 1 IN DIGITS-ONLY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(3) VALUE ZERO.
       01 A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SEVEN TO A.
           DISPLAY "OK " A.
           STOP RUN.
