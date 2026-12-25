      *>--- conformance-case
      *> id: ordinal_date_year_bounds
      *> rules: [GR-15.3.1.5-p1, 2014-GR-15.3.1.1.4-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.1.5 p1 (GR-15.3.1.5-p1): "The year
      *> subfield of the data (corresponding to 'YYYY' in the format)
      *> shall contain a value greater than 1600 and less than or equal
      *> to 9999."
      *> An ordinal date with a year below 1601 is rejected at the
      *> position that makes it so.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD"
               "1600001") TO R
           DISPLAY "Y1600=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD"
               "1601001") TO R
           DISPLAY "Y1601=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYY-DDD"
               "9999-365") TO R
           DISPLAY "Y9999=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYY-DDD"
               "1600-001") TO R
           DISPLAY "X1600=" R
           STOP RUN.
