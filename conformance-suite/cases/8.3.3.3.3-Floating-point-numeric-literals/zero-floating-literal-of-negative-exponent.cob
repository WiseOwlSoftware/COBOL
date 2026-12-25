      *>--- conformance-case
      *> id: zero-floating-literal-of-negative-exponent
      *> rules: [2002-SR-8.3.1.2.2.2-4, 2014-SR-8.3.1.2.2.2-4,
      *>    SR-8.3.3.3.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: zero-floating-literal-of-negative-exponent-control
      *>---
      *> §2023:8.3.3.3.3 SR4: when every digit of the significand is
      *> zero, "neither significand nor exponent shall have a negative
      *> sign". The exponent on the marked line has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZEREXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE 0.0E-0 TO X.
           DISPLAY "OK".
           STOP RUN.
