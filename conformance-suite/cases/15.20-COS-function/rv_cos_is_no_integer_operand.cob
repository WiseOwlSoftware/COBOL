      *>--- conformance-case
      *> id: rv_cos_is_no_integer_operand
      *> rules: [RV-15.20.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 15.20.1 with 8.4.3.2.3 SR11: COS is a
      *> numeric function, so it is no argument of CHAR, which takes an
      *> integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNICOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(FUNCTION COS(0)) TO C
           DISPLAY C
           STOP RUN.
