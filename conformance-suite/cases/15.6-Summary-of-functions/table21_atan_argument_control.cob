      *>--- conformance-case
      *> id: table21_atan_argument_control
      *> rules: [RV-15.6-T21.5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.5): "ATAN | Num1 |
      *> Num | Arctangent of argument-1"
      *> The control of table21_atan_argument_refused: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "1234".
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ATAN(1)
           DISPLAY "OK"
           STOP RUN.
