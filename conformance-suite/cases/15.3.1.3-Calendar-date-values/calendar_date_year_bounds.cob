      *>--- conformance-case
      *> id: calendar_date_year_bounds
      *> rules: [GR-15.3.1.3-p1, 2014-GR-15.3.1.1.2-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.1.3 p1 (GR-15.3.1.3-p1): "The year
      *> subfield of the data (corresponding to 'YYYY' in the format)
      *> shall contain a value greater than 1600 and less than or equal
      *> to 9999."
      *> Year 1600 is rejected at its fourth position and 9999 is
      *> accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD"
               "16000101") TO R
           DISPLAY "Y1600=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD"
               "16010101") TO R
           DISPLAY "Y1601=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD"
               "99991231") TO R
           DISPLAY "Y9999=" R
           STOP RUN.
