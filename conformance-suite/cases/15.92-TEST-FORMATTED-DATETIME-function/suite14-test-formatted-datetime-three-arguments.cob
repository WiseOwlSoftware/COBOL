      *>--- conformance-case
      *> id: suite14-test-formatted-datetime-three-arguments
      *> rules: [2014-FMT-15.85.1, FMT-15.92.2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_format_argument_counts
      *> source-format: fixed
      *>---
      *> §2014:15.3 p1: "The definition of a function specifies the
      *> number of arguments required, which may be zero, one, or more."
      *> TEST-FORMATTED-DATETIME is written with three arguments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WXCFPCD.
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
<<             FUNCTION TEST-FORMATTED-DATETIME("hhmmss" X X)
           MOVE N TO R
           DISPLAY "TEST=" R
           COMPUTE N = FUNCTION SECONDS-PAST-MIDNIGHT
           IF N >= 0 AND N <= 86400
               DISPLAY "MIDNIGHT IN RANGE"
           END-IF
           STOP RUN.
