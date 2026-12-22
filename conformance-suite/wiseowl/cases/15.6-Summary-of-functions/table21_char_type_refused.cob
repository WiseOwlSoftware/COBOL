      *>--- conformance-case
      *> id: table21_char_type_refused
      *> rules: [RV-15.6-T21.9]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.9): "CHAR | Int1 |
      *> Anum | Character in position argument-1 of the alphanumeric
      *> program collating sequence"
      *> The one violation is FUNCTION CHAR, of type alphanumeric, as an
      *> arithmetic operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       01 A PIC X(99).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION CHAR(66)
           STOP RUN.
