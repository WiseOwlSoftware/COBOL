      *>--- conformance-case
      *> id: 1989-AR-A_2_31_3-1
      *> rules: [1989-AR-A.2.31.3-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the argument is a literal, so its length is in the
      *>    source"}
      *> control: character_arguments_of_the_character_functions
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.31.3 AR1 (THE ORD FUNCTION): "Argument-1 must be one
      *> character in length and must be class alphabetic or
      *> alphanumeric." The literal of the marked line is alphanumeric
      *> and has two characters. A compiler that checks the class alone
      *> and takes the first character accepts the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS A123.
       SPECIAL-NAMES.
           ALPHABET A123 IS "1" "2" "3".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3) VALUE "123".
       01 X1 PIC X VALUE "2".
       01 N3 PIC 9(3) VALUE 123.
       01 N1 PIC 9 VALUE 2.
       01 E PIC X(3).
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOWER-CASE (X3) TO E
           DISPLAY "LOWER-CASE " E
           MOVE FUNCTION REVERSE (X3) TO E
           DISPLAY "REVERSE    " E
           MOVE FUNCTION UPPER-CASE (X3) TO E
           DISPLAY "UPPER-CASE " E
<<         COMPUTE R = FUNCTION ORD ("12") MOVE R TO E
           DISPLAY "ORD        " E
           STOP RUN.
