      *>--- conformance-case
      *> id: rv_highest_algebraic_national_no_integer
      *> rules: [RV-15.43.1-T1.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 8.4.3.2.3 SR11: HIGHEST-ALGEBRAIC is here a
      *> numeric function, so it shall not stand where an integer is
      *> required. The FACTORIAL line, over the integer function
      *> INTEGER, is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNIHINAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 V PIC 9V9 VALUE 2.5.
       01 E PIC Z9.
       01 EN PIC Z9 USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL(
             FUNCTION INTEGER(V))
           COMPUTE R = FUNCTION MOD(
             FUNCTION HIGHEST-ALGEBRAIC(EN) 7)
           STOP RUN.
