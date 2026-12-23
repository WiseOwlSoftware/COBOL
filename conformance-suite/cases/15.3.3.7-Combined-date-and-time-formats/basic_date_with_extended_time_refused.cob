      *>--- conformance-case
      *> id: basic_date_with_extended_time_refused
      *> rules: [GR-15.3.3.7-p3]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.7 p3 (GR-15.3.3.7-p3):
      *> "Combinations of basic date formats with extended time formats,
      *> or of extended date formats with basic time formats, are not
      *> allowed."
      *> The one violation is a format joining a basic date to an
      *> extended time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYYMMDDThh:mm:ss" 1 1) TO A
           STOP RUN.
