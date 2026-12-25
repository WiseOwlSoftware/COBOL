      *>--- conformance-case
      *> id: l1c01_arithmetic_clause_forms
      *> rules: [FMT-11.9.5.1, 2014-SR-8.10-T1.65, 2014-FMT-11.9.4.1,
      *>    2014-FMT-11.9.1, SR-8.10-T3.18]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:11.9.5.1 (§2014:11.9.4.1): ARITHMETIC IS and one of its
      *> alternatives; IS is not underlined, so it is an optional word.
      *> NATIVE and STANDARD-DECIMAL are each written with it and without
      *> it. A contained program with an OPTIONS paragraph of its own
      *> overrides the clause of the program that contains it
      *> (§2023:11.9.4 GR1).
      *> In standard-decimal arithmetic the value of SQRT is "the exact
      *> square root of argument-1 rounded to 34 digits":
      *> 1.414213562373095048801688724209698 for 2, and its first 30
      *> decimals are moved. Under NATIVE the sum of two short operands
      *> is shown.
      *> Fails if a form is refused, or if the clause without IS is
      *> ignored: another arithmetic seldom has the 30 decimals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01H.
       OPTIONS.
           ARITHMETIC NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V99.
       01 W-E PIC 9.99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = 1.5 + 1.25
           MOVE W TO W-E
           DISPLAY "NATIVE, NO IS " W-E
           CALL "L1C01H1"
           CALL "L1C01H2"
           CALL "L1C01H3"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01H1.
       OPTIONS.
           ARITHMETIC STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9(30).
       01 W-E PIC 9.9(30).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = FUNCTION SQRT(2)
           MOVE W TO W-E
           DISPLAY "STANDARD-DECIMAL, NO IS " W-E
           GOBACK.
       END PROGRAM L1C01H1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01H2.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9(30).
       01 W-E PIC 9.9(30).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = FUNCTION SQRT(2)
           MOVE W TO W-E
           DISPLAY "STANDARD-DECIMAL " W-E
           GOBACK.
       END PROGRAM L1C01H2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01H3.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V99.
       01 W-E PIC 9.99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = 1.5 + 2.25
           MOVE W TO W-E
           DISPLAY "NATIVE " W-E
           GOBACK.
       END PROGRAM L1C01H3.
       END PROGRAM L1C01H.
