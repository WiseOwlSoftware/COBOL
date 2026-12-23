      *>--- conformance-case
      *> id: table21_exp10_type_refused
      *> rules: [RV-15.6-T21.29]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.29): "EXP10 | Num1 |
      *> Num | 10 raised to the power argument-1"
      *> The one violation is FUNCTION EXP10, of type numeric, where
      *> FACTORIAL requires an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL
               (FUNCTION EXP10(0))
           STOP RUN.
