      *>--- conformance-case
      *> id: basic_date_with_basic_time_control
      *> rules: [GR-15.3.3.7-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.7 p3 (GR-15.3.3.7-p3):
      *> "Combinations of basic date formats with extended time formats,
      *> or of extended date formats with basic time formats, are not
      *> allowed."
      *> The control of basic_date_with_extended_time_refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" 1 1) TO A
           DISPLAY "OK"
           STOP RUN.
