      *>--- conformance-case
      *> id: suite14_test_formatted_datetime_same_type
      *> rules: [2014-AR-15.85.2-3, AR-15.92.3-2, 2014-FMT-15.85.1,
      *>    FMT-15.92.2, 2014-AR-15.85.2-2, 2014-GR-15.3.1.1.2-p3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.85.2 AR3: "Argument-2 shall be of the same type as
      *> argument-1."
      *> Each format is tested with an item of its own type. 2024-02-30
      *> is first wrong at its seventh character, since 3 begins no day
      *> of February, 2024-02-29 is a date, and month 13 is first wrong
      *> at its sixth character, since 1 may begin a month. A compiler
      *> that takes no national pair refuses the program; the mixed
      *> pairs are refused by 2014-AR-15_85_2-3 and
      *> suite14-test-formatted-datetime-national-format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1CN3CUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "20240230".
       01 N PIC N(8) VALUE N"20240229".
       01 M PIC N(8) VALUE N"20241301".
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD" A) TO R
           DISPLAY "ALPHANUMERIC=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(N"YYYYMMDD" N) TO R
           DISPLAY "NATIONAL=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME(N"YYYYMMDD" M) TO R
           DISPLAY "NATIONAL MONTH 13=" R
           STOP RUN.
