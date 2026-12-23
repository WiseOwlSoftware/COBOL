      *>--- conformance-case
      *> id: hexadecimal_literal_lower_case_digits
      *> rules: [SR-8.3.3.2.3-5, SR-8.3.3.4.3-3,
      *>    2014-SR-8.3.1.2.1.2-5, 2014-SR-8.3.1.2.3.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.2.3 SR5 and §2023:8.3.3.4.3 SR3 (§2014:8.3.1.2.1.2
      *> SR5, §2014:8.3.1.2.3.2 SR3) ask for hexadecimal digits, and a
      *> to f are equal to A to F. Neither format needs a digit: a
      *> literal without one has zero length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXLOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2).
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE X"4a4B" TO X.
           DISPLAY "1=" X.
           MOVE x'4A4b' TO X.
           DISPLAY "2=" X.
           DISPLAY "3=" BX"aBcDeF".
           DISPLAY "4=" bx'0f'.
           COMPUTE L = FUNCTION LENGTH(X"").
           DISPLAY "5=" L.
           COMPUTE L = FUNCTION LENGTH(BX"").
           DISPLAY "6=" L.
           STOP RUN.
