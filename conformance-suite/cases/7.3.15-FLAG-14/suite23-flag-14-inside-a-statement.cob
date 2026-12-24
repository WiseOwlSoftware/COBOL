      *>--- conformance-case
      *> id: suite23-flag-14-inside-a-statement
      *> rules: [SR-7.3.15.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_flag_14_between_clauses_and_statements
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.3 SR1: "The FLAG-14 directive may be specified
      *> only between clauses in divisions other than the procedure
      *> division and only between statements in the procedure
      *> division." The marked one stands inside a DISPLAY statement.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FL14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X
       >>FLAG-14 OFF
           VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
       >>FLAG-14 OFF
           DISPLAY "B"
           DISPLAY "C"
<<     >>FLAG-14 OFF
               "D"
           STOP RUN.
