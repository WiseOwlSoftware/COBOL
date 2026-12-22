      *>--- conformance-case
      *> id: table21_current_date_type_control
      *> rules: [RV-15.6-T21.15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.15): "CURRENT-DATE |
      *> | Anum | Current date and time and local time differential"
      *> The control of table21_current_date_type_refused: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       01 A PIC X(99).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CURRENT-DATE TO A
           DISPLAY "OK"
           STOP RUN.
