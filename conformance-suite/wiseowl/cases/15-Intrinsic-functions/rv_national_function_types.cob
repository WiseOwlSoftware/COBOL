      *>--- conformance-case
      *> id: rv_national_function_types
      *> rules: [RV-15.38.1-T1.2, RV-15.41.1-T1.2, RV-15.57.1-T1.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023: the function follows a national argument or
      *> format and is of type national. FUNCTION DISPLAY-OF takes
      *> class national only (15.26.3 AR1), so an alphanumeric result
      *> is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(3) VALUE N"ABC".
       01 N2 PIC N(3) VALUE N"XYZ".
       01 X PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION DISPLAY-OF(FUNCTION LOWER-CASE(N1)) TO X
           DISPLAY "LOWER [" X(1:3) "]"
           MOVE FUNCTION DISPLAY-OF(FUNCTION MAX(N1 N2)) TO X
           DISPLAY "MAX [" X(1:3) "]"
           MOVE FUNCTION DISPLAY-OF(FUNCTION MIN(N1 N2)) TO X
           DISPLAY "MIN [" X(1:3) "]"
           MOVE FUNCTION DISPLAY-OF(
             FUNCTION FORMATTED-TIME(N"hhmmss" 45296)) TO X
           DISPLAY "TIME [" X(1:6) "]"
           MOVE FUNCTION DISPLAY-OF(FUNCTION
             FORMATTED-CURRENT-DATE(N"YYYYMMDDThhmmss")) TO X
           DISPLAY "NOW [" X(9:1) "]"
           STOP RUN.
