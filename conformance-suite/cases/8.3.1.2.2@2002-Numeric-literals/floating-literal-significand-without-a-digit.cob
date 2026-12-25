      *>--- conformance-case
      *> id: floating-literal-significand-without-a-digit
      *> rules: [2002-SR-8.3.1.2.2.2-2, 2014-SR-8.3.1.2.2.2-2,
      *>    SR-8.3.3.3.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating_literal_significand_of_one_digit
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.2.2 SR2: "The significand shall be 1 through 31
      *> digits in length." (§2014:8.3.1.2.2.2 SR2, §2023:8.3.3.3.3 SR2:
      *> "from 1 to 36 digits"). The significand of the marked line is a
      *> decimal point alone.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTNODIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE X = .E2.
           IF X = 50 DISPLAY "FIFTY".
           STOP RUN.
