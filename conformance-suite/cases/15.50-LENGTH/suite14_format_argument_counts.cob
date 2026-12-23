      *>--- conformance-case
      *> id: suite14_format_argument_counts
      *> rules: [2014-FMT-15.46.1, FMT-15.50.2, 2014-FMT-15.74.1,
      *>    FMT-15.79.2, 2014-FMT-15.75.1, FMT-15.80.2,
      *>    2014-FMT-15.85.1, FMT-15.92.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.3 p1: "The definition of a function specifies the
      *> number of arguments required, which may be zero, one, or more."
      *> Four functions with the number of arguments their formats
      *> print: one, two, two and none. 01:02:03 is 3723 seconds past
      *> midnight. The control of the suite14-*-arguments cases, each of
      *> which gives one of them another number of arguments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5SMVYG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5)V9(3).
       01 X PIC X(6) VALUE "010203".
       01 R PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION LENGTH(X) END-COMPUTE
           MOVE N TO R
           DISPLAY "LENGTH=" R
           COMPUTE N =
               FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss" X)
           MOVE N TO R
           DISPLAY "SECONDS=" R
           COMPUTE N =
               FUNCTION TEST-FORMATTED-DATETIME("hhmmss" X)
           MOVE N TO R
           DISPLAY "TEST=" R
           COMPUTE N = FUNCTION SECONDS-PAST-MIDNIGHT
           IF N >= 0 AND N <= 86400
               DISPLAY "MIDNIGHT IN RANGE"
           END-IF
           STOP RUN.
