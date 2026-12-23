      *>--- conformance-case
      *> id: rv_numval_f_is_no_integer_operand
      *> rules: [RV-15.69.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 8.4.3.2.3 SR11: a numeric function shall not
      *> stand where an integer operand is required. The first COMPUTE,
      *> over the integer function INTEGER, is legal. The violation is
      *> NUMVAL-F in the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNJ02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 V PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION MOD(
             FUNCTION INTEGER(V) 7)
           COMPUTE R = FUNCTION MOD(
             FUNCTION NUMVAL-F("3") 7)
           STOP RUN.
