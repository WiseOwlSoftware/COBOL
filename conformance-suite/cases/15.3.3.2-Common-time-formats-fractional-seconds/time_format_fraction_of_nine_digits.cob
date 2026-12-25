      *>--- conformance-case
      *> id: time_format_fraction_of_nine_digits
      *> rules: [GR-15.3.3.2-p3, 2014-GR-15.3.1.2.1.2-p3,
      *>    2014-GR-15.3.1.2.1.2-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.3.1.2.1.2 p3: "The implementor defines the maximum
      *> number of digit positions that may be specified in the decimal
      *> fraction portion of the seconds subfield of a time format;
      *> that maximum shall be greater than or equal to nine." Every
      *> number of s from one to nine after the period is therefore a
      *> time format on every implementation.
      *>
      *> 45296.5 is 12 x 3600 + 34 x 60 + 56.5. The value is exact in
      *> one digit, so the digits that follow are zeros. The extended
      *> format keeps its period in the data and the basic one does not
      *> (p1, p2 of the same clause).
      *>
      *> S9 has nine digits after the point that all count: the
      *> returned value is a representation of the time in argument-2
      *> (§2014:15.37.3 RV1, §2023:15.41.4 RV1), so each of them stands
      *> in the result. A compiler that keeps the time in units of 100
      *> nanoseconds gives 0 for the last two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SEC PIC 9(5)V9 VALUE 45296.5.
       01  S9 PIC 9(5)V9(9) VALUE 45296.123456789.
       01  R PIC X(20).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME ("hh:mm:ss.s", SEC) TO R.
           DISPLAY "[" R "]".
           MOVE FUNCTION FORMATTED-TIME
               ("hh:mm:ss.sssssssss", SEC) TO R.
           DISPLAY "[" R "]".
           MOVE FUNCTION FORMATTED-TIME
               ("hhmmss.sssssssss", SEC) TO R.
           DISPLAY "[" R "]".
           MOVE FUNCTION FORMATTED-TIME
               ("hh:mm:ss.sssssssss", S9) TO R.
           DISPLAY "[" R "]".
           STOP RUN.
