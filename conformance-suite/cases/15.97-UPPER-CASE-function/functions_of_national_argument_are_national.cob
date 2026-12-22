      *>--- conformance-case
      *> id: functions_of_national_argument_are_national
      *> rules: [RV-15.97.1-T1.3, RV-15.78.1-T1.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.97.1 (RV-15.97.1-T1.3): "National |
      *> National"
      *> A function of a national argument is the argument of
      *> DISPLAY-OF, which takes only a national one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC N(3) VALUE N" aB".
       01 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(FUNCTION UPPER-CASE(NS)) TO X
           DISPLAY "UPPER-CASE [" X "]"
           MOVE FUNCTION DISPLAY-OF(FUNCTION TRIM(NS)) TO X
           DISPLAY "TRIM       [" X "]"
           MOVE FUNCTION DISPLAY-OF(FUNCTION LOWER-CASE(NS)) TO X
           DISPLAY "LOWER-CASE [" X "]"
           MOVE FUNCTION DISPLAY-OF(FUNCTION REVERSE(NS)) TO X
           DISPLAY "REVERSE    [" X "]"
           STOP RUN.
