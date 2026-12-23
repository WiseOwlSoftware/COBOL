      *>--- conformance-case
      *> id: table21_fraction_part_type_refused
      *> rules: [RV-15.6-T21.36]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.36): "FRACTION-PART |
      *> Num1 | Num | Fraction part of argument-1"
      *> The one violation is FUNCTION FRACTION-PART, of type numeric,
      *> where FACTORIAL requires an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL
               (FUNCTION FRACTION-PART(1.5))
           STOP RUN.
