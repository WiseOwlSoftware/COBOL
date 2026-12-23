      *>--- conformance-case
      *> id: rv_acos_is_no_integer_operand
      *> rules: [RV-15.8.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 15.8.1 with 8.4.3.2.3 SR11: ACOS is a
      *> numeric function, so it is no argument of CHAR, which takes an
      *> integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNIACOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(FUNCTION ACOS(0.5)) TO C
           DISPLAY C
           STOP RUN.
