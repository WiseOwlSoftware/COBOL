      *>--- conformance-case
      *> id: table21_exp10_type_control
      *> rules: [RV-15.6-T21.29]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.29): "EXP10 | Num1 |
      *> Num | 10 raised to the power argument-1"
      *> The control of table21_exp10_type_refused: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION EXP10(0)
           DISPLAY "OK"
           STOP RUN.
