      *>--- conformance-case
      *> id: numeric-function-as-an-integer-argument
      *> rules: [2014-SR-8.4.2.2.2-11, SR-8.4.3.2.3-11,
      *>    2002-SR-8.4.2.2.2-9, RV-15.7.1-T1.2, 2014-RV-15.7-T1.2,
      *>    2002-RV-15.6-T1.2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The row gives the type of the function, and SR11 of the
      *>    function-identifier, a syntax rule, bars a numeric function
      *>    where an integer operand is required"}
      *> control: numeric-function-as-an-integer-argument-control
      *>---
      *> §2023:8.4.3.2.3 SR11: "A numeric function shall not be
      *> specified where an integer operand is required". ABS of the
      *> numeric item W-F is a numeric function (§2023:15.7.1), and
      *> FACTORIAL takes an integer. Fails if ABS is typed integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFNINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-F PIC 9V9 VALUE 6.5.
       01 W-R PIC 9(4).
       PROCEDURE DIVISION.
<<         COMPUTE W-R = FUNCTION FACTORIAL(FUNCTION ABS(W-F))
           IF W-R = 720
               DISPLAY "OK"
           END-IF
           STOP RUN.
