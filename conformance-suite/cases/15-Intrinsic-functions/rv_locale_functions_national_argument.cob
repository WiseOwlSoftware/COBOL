      *>--- conformance-case
      *> id: rv_locale_functions_national_argument
      *> rules: [RV-15.52.1-p2, RV-15.53.1-p2, 2002-RV-15.41-p2,
      *>    2002-RV-15.42-p2, 2014-RV-15.49-p2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.52.1, 15.53.1: LOCALE-DATE and LOCALE-
      *> TIME are alphanumeric functions for a national argument too:
      *> the result moves to an alphanumeric item and equals that of
      *> the alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVLOCNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(80).
       01 A PIC X(80).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LOCALE-DATE(N"20230115") TO R
           MOVE FUNCTION LOCALE-DATE("20230115") TO A
           IF R = A AND R NOT = SPACES DISPLAY "DATE SAME" END-IF
           MOVE FUNCTION LOCALE-TIME(N"134500") TO R
           MOVE FUNCTION LOCALE-TIME("134500") TO A
           IF R = A AND R NOT = SPACES DISPLAY "TIME SAME" END-IF
           STOP RUN.
