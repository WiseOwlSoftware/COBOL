      *>--- conformance-case
      *> id: pb8310_combined_datetime_of_nested_sum
      *> rules: [RV-15.17.4-1, DOC-A.1-123]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB8310 - a function whose argument is a SUM of a
      *> function's value, inside an arithmetic expression.
      *> §2023:15.17.4 RV1: "The equivalent arithmetic expression is
      *> as follows: argument-1 + (argument-2 / 100000)".
      *> Native arithmetic takes each value exactly (DOC-A.1-123).
      *> By hand, with D = 7.25 and INTEGER (D) = 7:
      *>   A  (150000 + (7 + 0.5) / 100000 + 1) * 2 = 300002.00015
      *>   B  (150000 + (MOD (7, 5) / 4) / 100000 + 1) * 2
      *>      = (150001 + 0.5 / 100000) * 2 = 300002.00001
      *>   C  (FRACTION-PART (7 + 0.5) + 1) * 2 = 3
      *>   D  (INTEGER ((7 + 0.5) * 2) + 1) * 2 = 32
      *> A compiler that predicts one form of the value and computes
      *> another cannot translate A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8310.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(3)V9(3) VALUE 7.25.
       01 V PIC 9(8)V9(12).
       01 V-E PIC 9(8).9(12).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE V = (FUNCTION COMBINED-DATETIME
             (150000 FUNCTION SUM (FUNCTION INTEGER (D) 0.5)) + 1) * 2.
           MOVE V TO V-E.
           DISPLAY "A " V-E.
           COMPUTE V = (FUNCTION COMBINED-DATETIME
             (150000 FUNCTION MOD (FUNCTION INTEGER (D) 5) / 4) + 1)
             * 2.
           MOVE V TO V-E.
           DISPLAY "B " V-E.
           COMPUTE V = (FUNCTION FRACTION-PART
             (FUNCTION SUM (FUNCTION INTEGER (D) 0.5)) + 1) * 2.
           MOVE V TO V-E.
           DISPLAY "C " V-E.
           COMPUTE V = (FUNCTION INTEGER
             (FUNCTION SUM (FUNCTION INTEGER (D) 0.5)
             * FUNCTION NUMVAL ("2")) + 1) * 2.
           MOVE V TO V-E.
           DISPLAY "D " V-E.
           STOP RUN.
