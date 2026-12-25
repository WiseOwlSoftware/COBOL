      *>--- conformance-case
      *> id: floating_literal_significand_of_one_digit
      *> rules: [2002-SR-8.3.1.2.2.2-2, 2014-SR-8.3.1.2.2.2-2,
      *>    SR-8.3.3.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.2.2 SR2 (§2014:8.3.1.2.2.2 SR2, §2023:8.3.3.3.3
      *> SR2): a significand of one digit, the least the rule permits.
      *> 0.5 times 10 to the power 2 is 50.
      *> The control of floating-literal-significand-without-a-digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTONEDG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X = .5E2.
           IF X = 50 DISPLAY "FIFTY".
           STOP RUN.
