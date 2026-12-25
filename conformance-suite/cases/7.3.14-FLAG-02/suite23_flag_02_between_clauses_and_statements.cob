      *>--- conformance-case
      *> id: suite23_flag_02_between_clauses_and_statements
      *> rules: [SR-7.3.14.3-1, FMT-7.3.14.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.3 SR1: "The FLAG-02 directive may be specified
      *> only between clauses in divisions other than the procedure
      *> division and only between statements in the procedure
      *> division." One stands between two clauses, one between two
      *> statements.
      *> The control of suite23-flag-02-inside-a-clause,
      *> suite23-flag-02-inside-a-statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FL02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X
<<     >>FLAG-02 OFF
           VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
       >>FLAG-02 OFF
           DISPLAY "B"
           DISPLAY "C" "D"
           STOP RUN.
