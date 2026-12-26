      *>--- conformance-case
      *> id: common_time_value_bounds
      *> rules: [GR-15.3.3.3-p2, GR-7.3.17.4-7, 2014-GR-7.3.15.3-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.3 p2 (GR-15.3.3.3-p2): "The
      *> minutes subfield of the data (corresponding to mm in a common
      *> time format) shall contain a value from 00 to 59 inclusive."
      *> Minute 60 in a common time value is rejected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss"
               "120000") TO R
           DISPLAY "M00=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss"
               "125900") TO R
           DISPLAY "M59=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss"
               "126000") TO R
           DISPLAY "M60=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss"
               "12:60:00") TO R
           DISPLAY "XM60=" R
           STOP RUN.
