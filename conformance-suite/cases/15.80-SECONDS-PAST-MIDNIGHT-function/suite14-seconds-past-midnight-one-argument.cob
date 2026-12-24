      *>--- conformance-case
      *> id: suite14-seconds-past-midnight-one-argument
      *> rules: [2014-FMT-15.75.1, FMT-15.80.2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_format_argument_counts
      *> source-format: fixed
      *>---
      *> §2014:15.3 p1: "The definition of a function specifies the
      *> number of arguments required, which may be zero, one, or more."
      *> SECONDS-PAST-MIDNIGHT is written with an argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1KM8GQH.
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
<<         COMPUTE N = FUNCTION SECONDS-PAST-MIDNIGHT(1)
           IF N >= 0 AND N <= 86400
               DISPLAY "MIDNIGHT IN RANGE"
           END-IF
           STOP RUN.
