      *>--- conformance-case
      *> id: table21_atan_argument_refused
      *> rules: [RV-15.6-T21.5]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.5): "ATAN | Num1 |
      *> Num | Arctangent of argument-1"
      *> The one violation is FUNCTION ATAN of an alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "1234".
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ATAN(X)
           STOP RUN.
