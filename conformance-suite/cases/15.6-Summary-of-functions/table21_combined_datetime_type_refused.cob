      *>--- conformance-case
      *> id: table21_combined_datetime_type_refused
      *> rules: [RV-15.6-T21.11]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.11):
      *> "COMBINED-DATETIME | Int1, Num2 | Num | Numeric representation
      *> of combined integer date and standard numeric time"
      *> The one violation is FUNCTION COMBINED-DATETIME, of type
      *> numeric, where FACTORIAL requires an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL
               (FUNCTION COMBINED-DATETIME(1, 1))
           STOP RUN.
