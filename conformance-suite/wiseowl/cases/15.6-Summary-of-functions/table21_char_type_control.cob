      *>--- conformance-case
      *> id: table21_char_type_control
      *> rules: [RV-15.6-T21.9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.9): "CHAR | Int1 |
      *> Anum | Character in position argument-1 of the alphanumeric
      *> program collating sequence"
      *> The control of table21_char_type_refused: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       01 A PIC X(99).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(66) TO A
           DISPLAY "OK"
           STOP RUN.
