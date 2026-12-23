      *>--- conformance-case
      *> id: rv_combined_datetime_is_no_integer_operand
      *> rules: [RV-15.17.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 15.17.1 with 8.4.3.2.3 SR11: COMBINED-
      *> DATETIME is a numeric function, so it is no argument of CHAR,
      *> which takes an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNICOMBINEDDATETIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(FUNCTION COMBINED-DATETIME(143951 1)) TO C
           DISPLAY C
           STOP RUN.
