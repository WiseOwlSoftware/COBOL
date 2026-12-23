      *>--- conformance-case
      *> id: rv_test_day_alphanumeric_argument_refused
      *> rules: [RV-15.6-T21.85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 15.6 Table 21: the argument of TEST-DAY-
      *> YYYYDDD is an integer, so an alphanumeric item is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVTDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(7) VALUE "2023100".
       01 N PIC 9(7) VALUE 2023100.
       01 R PIC 9(7).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-DAY-YYYYDDD(A)
           DISPLAY "OK"
           STOP RUN.
