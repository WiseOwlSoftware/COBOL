      *>--- conformance-case
      *> id: week_date_year_bounds
      *> rules: [GR-15.3.1.7-p1, 2014-GR-15.3.1.1.6-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.1.7 p1 (GR-15.3.1.7-p1): "The year
      *> subfield of the data (corresponding to 'YYYY' in the format)
      *> shall contain a value greater than 1600 and less than or equal
      *> to 9999."
      *> A week date with a year below 1601 is rejected at the position
      *> that makes it so.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYWwwD"
               "1600W011") TO R
           DISPLAY "Y1600=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYWwwD"
               "1601W011") TO R
           DISPLAY "Y1601=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYY-Www-D"
               "9999-W52-5") TO R
           DISPLAY "Y9999=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYY-Www-D"
               "1600-W01-1") TO R
           DISPLAY "X1600=" R
           STOP RUN.
