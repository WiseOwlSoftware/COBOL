      *>--- conformance-case
      *> id: lower-case-numeric-argument
      *> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8,
      *>    2002-SR-8.4.2.2.2-6, 1985-SR-IV.4.3.8.3.3-1, AR-15.57.3-1,
      *>    2014-AR-15.53.2-1, 2002-AR-15.45.2-1, 1989-AR-A.2.22.3-1,
      *>    1989-AR-A.2.2-3]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "The argument rule states the number, class,
      *>    category or type of an argument, and SR8 of the
      *>    function-identifier sends to it"}
      *> control: character_arguments_of_the_character_functions
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> Argument-1 of LOWER-CASE is of class alphabetic,
      *> alphanumeric or national; N3 is of class numeric
      *> (§2023:15.57.3 AR1, §2023:8.4.3.2.3 SR8). The control has
      *> the same program with an argument that the function takes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARACTE.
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
<<         MOVE FUNCTION LOWER-CASE (N3) TO E
           DISPLAY "LOWER-CASE " E
           MOVE FUNCTION REVERSE (X3) TO E
           DISPLAY "REVERSE    " E
           MOVE FUNCTION UPPER-CASE (X3) TO E
           DISPLAY "UPPER-CASE " E
           COMPUTE R = FUNCTION ORD (X1) MOVE R TO E
           DISPLAY "ORD        " E
           STOP RUN.
