      *>--- conformance-case
      *> id: rv_seconds_from_formatted_time_is_no_integer_operand
      *> rules: [RV-15.79.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 8.4.3.2.3 SR11: a numeric function shall not
      *> stand where an integer operand is required. The first COMPUTE,
      *> over the integer function INTEGER, is legal. The violation is
      *> SECONDS-FROM-FORMATTED-TIME in the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNJ07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 V PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION MOD(
             FUNCTION INTEGER(V) 7)
           COMPUTE R = FUNCTION MOD(
             FUNCTION SECONDS-FROM-FORMATTED-TIME(
               "hhmmss" "000003") 7)
           STOP RUN.
