      *>--- conformance-case
      *> id: character_arguments_of_the_character_functions
      *> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8,
      *>    2002-SR-8.4.2.2.2-6, 1985-SR-IV.4.3.8.3.3-1, AR-15.57.3-1,
      *>    2014-AR-15.53.2-1, 2002-AR-15.45.2-1, AR-15.78.3-1,
      *>    2014-AR-15.73.2-1, 2002-AR-15.65.2-1, AR-15.97.3-1,
      *>    2014-AR-15.90.2-1, 2002-AR-15.78.2-1, AR-15.70.3-1,
      *>    2014-AR-15.65.2-1, 2002-AR-15.57.2-1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of lower-case-numeric-argument and the other
      *> tests that name it: each function has an argument of the
      *> number, class, category and type that its definition asks
      *> for (§1985:IV.4.3.8.3.3 SR1, §2023:8.4.3.2.3 SR8). The
      *> flagged tests replace the argument in one statement each.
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
           MOVE FUNCTION LOWER-CASE (X3) TO E
           DISPLAY "LOWER-CASE " E
           MOVE FUNCTION REVERSE (X3) TO E
           DISPLAY "REVERSE    " E
           MOVE FUNCTION UPPER-CASE (X3) TO E
           DISPLAY "UPPER-CASE " E
           COMPUTE R = FUNCTION ORD (X1) MOVE R TO E
           DISPLAY "ORD        " E
           STOP RUN.
