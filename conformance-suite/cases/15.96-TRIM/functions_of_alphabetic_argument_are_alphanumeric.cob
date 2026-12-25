      *>--- conformance-case
      *> id: functions_of_alphabetic_argument_are_alphanumeric
      *> rules: [RV-15.96.1-T1.1, RV-15.97.1-T1.1, RV-15.78.1-T1.1, RV-15.6-T21.90,
      *>    2014-RV-15.6-T22.88]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.96.1 (RV-15.96.1-T1.1): "Alphabetic
      *> | Alphanumeric"
      *> ISO/IEC 1989:2023 §2023:15.97.1 (RV-15.97.1-T1.1): "Alphabetic
      *> | Alphanumeric"
      *> A function of a PIC A argument is taken where an alphabetic
      *> operand is not: TEST-NUMVAL admits alphanumeric and national
      *> arguments only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AL PIC A(4) VALUE "ab".
       01 N PIC 9(4).
       01 NE PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION TEST-NUMVAL(
               FUNCTION TRIM(AL))
           MOVE N TO NE
           DISPLAY "TRIM       " NE
           COMPUTE N = FUNCTION TEST-NUMVAL(
               FUNCTION UPPER-CASE(AL))
           MOVE N TO NE
           DISPLAY "UPPER-CASE " NE
           COMPUTE N = FUNCTION TEST-NUMVAL(
               FUNCTION LOWER-CASE(AL))
           MOVE N TO NE
           DISPLAY "LOWER-CASE " NE
           COMPUTE N = FUNCTION TEST-NUMVAL(
               FUNCTION REVERSE(AL))
           MOVE N TO NE
           DISPLAY "REVERSE    " NE
           COMPUTE N = FUNCTION TEST-NUMVAL(
               FUNCTION MAX(AL AL))
           MOVE N TO NE
           DISPLAY "MAX        " NE
           COMPUTE N = FUNCTION TEST-NUMVAL(
               FUNCTION MIN(AL AL))
           MOVE N TO NE
           DISPLAY "MIN        " NE
           STOP RUN.
