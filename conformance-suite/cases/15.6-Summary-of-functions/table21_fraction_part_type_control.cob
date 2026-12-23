      *>--- conformance-case
      *> id: table21_fraction_part_type_control
      *> rules: [RV-15.6-T21.36]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.36): "FRACTION-PART |
      *> Num1 | Num | Fraction part of argument-1"
      *> The control of table21_fraction_part_type_refused: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FRACTION-PART(1.5)
           DISPLAY "OK"
           STOP RUN.
