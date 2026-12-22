      *>--- conformance-case
      *> id: table21_current_date_type_refused
      *> rules: [RV-15.6-T21.15]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.15): "CURRENT-DATE |
      *> | Anum | Current date and time and local time differential"
      *> The one violation is FUNCTION CURRENT-DATE, of type
      *> alphanumeric, as an arithmetic operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       01 A PIC X(99).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION CURRENT-DATE
           STOP RUN.
