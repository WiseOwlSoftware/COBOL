      *>--- conformance-case
      *> id: rv_range_mixed_is_no_integer_operand
      *> rules: [RV-15.76.1-T1.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 8.4.3.2.3 SR11: a numeric function shall not
      *> stand where an integer operand is required. The first COMPUTE,
      *> over the integer function INTEGER, is legal. The violation is
      *> RANGE in the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNJ12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 V PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION MOD(
             FUNCTION INTEGER(V) 7)
           COMPUTE R = FUNCTION MOD(
             FUNCTION RANGE(1 V) 7)
           STOP RUN.
