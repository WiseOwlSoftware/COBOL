      *>--- conformance-case
      *> id: suite14-char-function-is-no-number
      *> rules: [2002-RV-15.5-T22.8, 2014-RV-15.6-T22.8, RV-15.6-T21.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 8: "CHAR | Int1 | Anum | Character in
      *> position argument-1"
      *> The type of CHAR is alphanumeric, so it is no operand of an
      *> arithmetic expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WYDO34T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION CHAR(50) + 1
           STOP RUN.
