      *>--- conformance-case
      *> id: one_expression_in_two_modes_of_arithmetic
      *> rules: [GR-8.8.1.1-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-2, A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.1: "Evaluation rules for arithmetic expressions
      *> depend on the mode of arithmetic in effect." Two programs
      *> evaluate 1 / 3 * 3 and differ in the ARITHMETIC clause only.
      *> STANDARD-DECIMAL, 34 decimal digits: 1 / 3 is 0.33...3, times
      *> 3 is 0.99...9, exactly, and that is not 1.
      *> STANDARD-BINARY, 113 bits (§2023:8.8.1.4.2): 1 / 3 is rounded
      *> down, by 2 ** -114 / 3, so times 3 it is 1 - 2 ** -114. The
      *> neighbours are 1 - 2 ** -113 and 1, equally near; without an
      *> INTERMEDIATE ROUNDING clause NEAREST-EVEN is implied
      *> (§2023:11.9.11.2 GR2), and that gives 1.
      *> Fails if every mode is evaluated by the rules of one of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWOMODE.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "TWOMDEC"
           CALL "TWOMBIN"
           STOP RUN.
       END PROGRAM TWOMODE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWOMDEC.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ONE PIC 9 VALUE 1.
       01  THREE PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MODE-P.
           IF ONE / THREE * THREE = ONE DISPLAY "DECIMAL EQUAL"
           ELSE DISPLAY "DECIMAL UNEQUAL" END-IF
           GOBACK.
       END PROGRAM TWOMDEC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWOMBIN.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ONE PIC 9 VALUE 1.
       01  THREE PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MODE-P.
           IF ONE / THREE * THREE = ONE DISPLAY "BINARY EQUAL"
           ELSE DISPLAY "BINARY UNEQUAL" END-IF
           GOBACK.
       END PROGRAM TWOMBIN.
