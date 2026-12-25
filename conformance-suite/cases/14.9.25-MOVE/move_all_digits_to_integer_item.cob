      *>--- conformance-case
      *> id: move_all_digits_to_integer_item
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR5: "It is permitted to move an ALL "literal"
      *> figurative constant (containing only digits) or an ALL
      *> symbolic-character (representing a digit) to an integer numeric
      *> item."
      *> N gets five nines, and S, a signed item of four digits, four
      *> sevens: the character 56 of STANDARD-1 is the digit 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVALLD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1
           SYMBOLIC CHARACTERS SEVEN IS 56 IN STD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5) VALUE 1.
       01 S PIC S9(4) VALUE -1.
       01 N-E PIC Z(5)9.
       01 S-E PIC +(5)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "9" TO N
           MOVE N TO N-E
           DISPLAY "LITERAL " N-E
           MOVE ALL SEVEN TO S
           MOVE S TO S-E
           DISPLAY "SYMBOLIC " S-E
           STOP RUN.
