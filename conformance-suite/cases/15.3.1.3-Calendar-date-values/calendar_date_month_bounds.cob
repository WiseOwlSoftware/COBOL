      *>--- conformance-case
      *> id: calendar_date_month_bounds
      *> rules: [GR-15.3.1.3-p2, 2014-GR-15.3.1.1.2-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.1.3 p2 (GR-15.3.1.3-p2): "The
      *> month subfield of the data (corresponding to 'MM' in the
      *> format) shall contain a value from 01 through 12 inclusive."
      *> Month 00 is rejected and month 12 accepted.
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
               "20000001") TO R
           DISPLAY "M00=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD"
               "20000101") TO R
           DISPLAY "M01=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD"
               "20001231") TO R
           DISPLAY "M12=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD"
               "20001301") TO R
           DISPLAY "M13=" R
           STOP RUN.
