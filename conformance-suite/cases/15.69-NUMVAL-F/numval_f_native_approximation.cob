      *>--- conformance-case
      *> id: numval_f_native_approximation
      *> rules: [RV-15.69.4-2, 2014-RV-15.64.3-2, AR-15.69.3-1, 2014-AR-15.64.2-5, AR-15.69.3-5,
      *>    2002-AR-15.56.2-1, 2014-AR-15.64.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.64.3 RV2: "If native arithmetic or standard-binary
      *> arithmetic is in effect, the returned value is an
      *> approximation of the numeric value represented by argument-1."
      *> No OPTIONS paragraph is written, so native arithmetic is in
      *> effect.
      *>
      *> How near the approximation is, is the implementor's, so the
      *> program shows no digit of it: it asks only whether the value
      *> lies within one part in a thousand of the number the string
      *> represents. The strings have a sign, spaces around it, and a
      *> positive and a negative exponent; a value that misses the
      *> sign, the exponent or its sign lies far outside.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E26.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE V = FUNCTION NUMVAL-F ("1.5E+2").
           IF V > 149.85 AND V < 150.15
               DISPLAY "150 OK" ELSE DISPLAY "150 WRONG".
           COMPUTE V = FUNCTION NUMVAL-F ("  - 25 E - 3 ").
           IF V < -0.024975 AND V > -0.025025
               DISPLAY "-0.025 OK" ELSE DISPLAY "-0.025 WRONG".
           COMPUTE V = FUNCTION NUMVAL-F (" +12345.678 ").
           IF V > 12333 AND V < 12358
               DISPLAY "12345.678 OK" ELSE DISPLAY "12345.678 WRONG".
           STOP RUN.
