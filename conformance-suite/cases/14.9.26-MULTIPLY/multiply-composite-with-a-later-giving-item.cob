      *>--- conformance-case
      *> id: multiply-composite-with-a-later-giving-item
      *> rules: [2002-SR-14.8.25.2-4, 2014-SR-14.9.25.2-4,
      *>    SR-14.9.26.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: multiply-composite-with-a-later-giving-item-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.25.2 SR4 (§2014:14.9.25.2 SR4, §2023:14.9.26.3 SR4):
      *> the composite of operands "is determined by using all of the
      *> operands in the statement".
      *> A has 12 digits after the decimal point; B has 10 before it, R1
      *> 19 and R2 20. With A, B and R1 the composite has 31 digits,
      *> which are permitted; R2 makes them 32.
      *> Fails if only the first item after GIVING is counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031MG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(12) VALUE 0.5.
       01 B PIC 9(10) VALUE 4.
       01 R1 PIC 9(19).
       01 R2 PIC 9(20).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MULTIPLY A BY B GIVING R1 R2
           IF R1 = 2 AND R2 = 2 DISPLAY "TWO TWO" END-IF
           STOP RUN.
