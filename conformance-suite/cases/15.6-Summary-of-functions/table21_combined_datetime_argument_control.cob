      *>--- conformance-case
      *> id: table21_combined_datetime_argument_control
      *> rules: [RV-15.6-T21.11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.11):
      *> "COMBINED-DATETIME | Int1, Num2 | Num | Numeric representation
      *> of combined integer date and standard numeric time"
      *> The control of table21_combined_datetime_argument_refused: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "1234".
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION COMBINED-DATETIME(1, 1)
           DISPLAY "OK"
           STOP RUN.
