      *>--- conformance-case
      *> id: suite14-combined-datetime-alphanumeric-time
      *> rules: [2014-RV-15.6-T22.10, RV-15.6-T21.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 10: "COMBINED-DATETIME | Int1, Num2 |
      *> Num"
      *> Argument-2 is an alphanumeric item where the table asks for a
      *> numeric argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1NEKO3J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "3600 ".
       01 N PIC 9(7)V9(9).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION COMBINED-DATETIME(100000 X)
           STOP RUN.
