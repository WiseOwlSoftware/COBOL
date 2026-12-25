      *>--- conformance-case
      *> id: week_date_letter_and_day_bounds
      *> rules: [GR-15.3.1.6-p1, GR-15.3.1.7-p4, 2014-GR-15.3.1.1.6-p4,
      *>    2014-GR-15.3.1.1.5-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.1.6 p1 (GR-15.3.1.6-p1): "The
      *> basic week date format contains eight characters: four
      *> uppercase 'Y' characters representing the year subfield; an
      *> uppercase 'W' character; two lowercase 'w' characters
      *> representing the week-of-year subfield; and a single uppercase
      *> 'D' character representing the day-of-week subfield."
      *> ISO/IEC 1989:2023 §2023:15.3.1.7 p4 (GR-15.3.1.7-p4): "The
      *> day-of-week subfield of the data (corresponding to 'D' in the
      *> format) shall contain a value from 1 through 7 inclusive,
      *> representing Monday through Sunday respectively."
      *> A lowercase w in week date data is rejected, and the day of the
      *> week is 1 through 7: 0 and 8 are rejected, 7 is accepted.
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
               "2021W011") TO R
           DISPLAY "W=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYWwwD"
               "2021w011") TO R
           DISPLAY "LOWW=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYWwwD"
               "2021W010") TO R
           DISPLAY "D0=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYWwwD"
               "2021W017") TO R
           DISPLAY "D7=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYWwwD"
               "2021W018") TO R
           DISPLAY "D8=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYY-Www-D"
               "2021W01-1x") TO R
           DISPLAY "NOH=" R
           STOP RUN.
