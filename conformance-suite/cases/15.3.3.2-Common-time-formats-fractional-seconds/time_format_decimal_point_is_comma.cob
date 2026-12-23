      *>--- conformance-case
      *> id: time_format_decimal_point_is_comma
      *> rules: [GR-15.3.3.2-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.2 p4 (GR-15.3.3.2-p4): "A comma
      *> is used as a decimal separator in a time format if the
      *> DECIMAL-POINT IS COMMA clause is specified."
      *> Under DECIMAL-POINT IS COMMA the fractional seconds of a time
      *> format are introduced by a comma.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss,ss"
               "12:34:56,78") TO R
           DISPLAY "EXT=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss,ss"
               "12:34:56.78") TO R
           DISPLAY "EXTPER=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss,ss"
               "12345678") TO R
           DISPLAY "BAS=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss,ss"
               "123456,78") TO R
           DISPLAY "BASSEP=" R
           STOP RUN.
